#!/bin/zsh
# Voice on a real iPad or iPhone: installs the given .ipa fresh, allows both prompts (double tap on
# Allow), speaks two English sentences from this Mac with a pause, taps Stop and prints the text.
# About 2 minutes. ASK JASON FIRST: it takes over the screen. The device must stay unlocked and near the Mac.
# Afterwards: voice.sh clean, and tell him it is free.
#
# Usage: DEVICE=<udid> voice.sh <RoastMate.ipa, ad hoc signed>   |   DEVICE=<udid> voice.sh clean
set -e
H=${0:A:h}; W=$HOME/Library/Caches/RoastMate-build/device-test; B=yyh.roastmate.app
: ${DEVICE:?set DEVICE to the udid from xcrun devicectl list devices}
if [ "$1" = clean ]; then
  for a in $B yyh.padprobe.host yyh.padprobe.ui.xctrunner; do xcrun devicectl device uninstall app --device $DEVICE $a --timeout 40 | tail -1; done; exit
fi
mkdir -p $W; rsync -a $H/project.yml $H/Host $H/UI $W/; cd $W; xcodegen generate -q
xcodebuild build-for-testing -project PadUI.xcodeproj -scheme PadUI -destination 'generic/platform=iOS' -derivedDataPath dd -allowProvisioningUpdates COMPILER_INDEX_STORE_ENABLE=NO -quiet
xcrun devicectl device uninstall app --device $DEVICE $B --timeout 40 || true
xcrun devicectl device install app --device $DEVICE "$1" --timeout 90
rm -rf t.log t.xcresult shots; touch t.log
( for i in {1..240}; do grep -qE "^STEP (speech|no speech)" t.log && { sleep 1; say -v Samantha "My roommate left the dirty dishes in the sink again"; sleep 3; say -v Samantha "I am so tired of this"; break; }; sleep 0.5; done ) &
xcodebuild test-without-building -xctestrun dd/Build/Products/PadUI_*.xctestrun -destination id=$DEVICE -only-testing:PadUI/PadUI/testVoice -resultBundlePath t.xcresult > t.log 2>&1 || true
grep -E "^STEP|error: |^Test Case.*(passed|failed)" t.log | awk '!x[$0]++' | cut -c1-300
xcrun xcresulttool export attachments --path t.xcresult --output-path shots > /dev/null
xcrun devicectl device info files --device $DEVICE --domain-type systemCrashLogs --timeout 30 | grep -i roast || echo "no RoastMate crash log"
echo "screenshots: $W/shots"
