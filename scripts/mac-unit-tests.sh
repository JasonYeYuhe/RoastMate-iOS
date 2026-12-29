#!/bin/zsh
# Runs the RoastMateTests suite on this Mac: no simulator, no signing, no 30 GB of free disk.
# First run about 2 minutes, later ones well under one. It does not replace preflight.sh
# before a release: the UI tests and the iPhone-only code are not in it.
#
# Expected here: testCuratedReason_sendableModes fails (it expects the iPhone wording).
#
# Usage: scripts/mac-unit-tests.sh
set -e
R=${0:A:h:h}
P=${ROASTMATE_MACTEST_DIR:-$HOME/Library/Caches/RoastMate-build/mac-tests}
KNOWN=testCuratedReason_sendableModes

mkdir -p $P/Sources/RoastMate $P/Tests/RoastMateTests
rsync -a --delete --exclude '* 2.*' $R/Shared/ $P/Sources/RoastMate/
rsync -a --delete --exclude '* 2.*' $R/RoastMateTests/ $P/Tests/RoastMateTests/
# Some tests read repo files by a path relative to their own.
for d in cloud-worker docs marketing metadata scripts Shared RoastMate RoastMateUITests; do
  ln -sfn $R/$d $P/Tests/$d
done
cat > $P/Package.swift <<'SWIFT'
// swift-tools-version:6.0
import PackageDescription
let f: [SwiftSetting] = ["NonisolatedNonsendingByDefault", "InferIsolatedConformances", "InferSendableFromCaptures", "GlobalActorIsolatedTypesUsability", "DisableOutwardActorInference"].map { .enableUpcomingFeature($0) }
let package = Package(name: "RoastMate", defaultLocalization: "en", platforms: [.macOS("15.0")],
  targets: [.target(name: "RoastMate", resources: [.process("Resources")], swiftSettings: f),
            .testTarget(name: "RoastMateTests", dependencies: ["RoastMate"], swiftSettings: f)])
SWIFT

cd $P
nice -n 10 swift build --build-tests -j 4 --disable-index-store --scratch-path $P/.b > build.log 2>&1 \
  || { grep "error" build.log | head -20; echo "build failed: $P/build.log"; exit 1; }
B=$P/.b/debug/RoastMateTests.xctest
mkdir -p $B/Contents/Resources
cp Sources/RoastMate/Resources/*.json $B/Contents/Resources/
for l in Sources/RoastMate/*.lproj; do rsync -a --delete $l $B/Contents/Resources/; done

# Four processes, split by test class.
rm -f shard-{0..3}.log
cls=($(grep -hoE "class [A-Za-z0-9_]+ *: *XCTestCase" Tests/RoastMateTests/*.swift | awk '{print $2}' | tr -d ':' | sort -u))
for i in 0 1 2 3; do
  sel=(); for ((k = 1; k <= $#cls; k++)); do (( (k - 1) % 4 == i )) && sel+=($cls[k]); done
  nice -n 10 xcrun xctest -XCTest ${(j:,:)sel} $B > shard-$i.log 2>&1 &
done
wait || true
for i in 0 1 2 3; do
  grep -q "Executed [0-9]* tests" shard-$i.log || { echo "part $i stopped early: $P/shard-$i.log"; exit 1; }
done
awk '/Executed [0-9]+ tests/ {n[FILENAME] = $2} END {for (x in n) t += n[x]; print t " tests ran"}' shard-*.log
grep -hE "Test Case .* failed" shard-*.log | grep -oE "\[[^]]+\]" | sort -u > failed.txt || true
grep -hE "error: -\[" shard-*.log | sed 's/.*error: -\[RoastMateTests\.//' | cut -c1-220 | sort -u || true
if grep -v "$KNOWN" failed.txt; then echo "FAILED"; exit 1; fi
echo "passed$([ -s failed.txt ] && echo ", except the known iPhone-wording test")"
