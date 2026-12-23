import XCTest
@testable import RoastMate

final class AgeGateTests: XCTestCase {

    private func style() -> StylePreset {
        StylePreset(
            id: "test", displayKey: "test.name", blurbKey: "test.blurb", icon: "star",
            tier: .free, temperature: 0.8, tags: [], systemPreamble: "Be witty.",
            examples: [], localesSupported: nil)
    }

    // MARK: - When to ask

    func testAsks_oncePerVersion_onTheUSStoreOnly() {
        XCTAssertTrue(AgeGate.shouldAsk(isBlocked: false, storefront: "USA", askedThisVersion: false))
        XCTAssertFalse(AgeGate.shouldAsk(isBlocked: false, storefront: "USA", askedThisVersion: true))
        XCTAssertFalse(AgeGate.shouldAsk(isBlocked: false, storefront: "TWN", askedThisVersion: false))
        XCTAssertFalse(AgeGate.shouldAsk(isBlocked: false, storefront: nil, askedThisVersion: false))
    }

    /// Otherwise "Check again" could never let an adult back in.
    func testAsks_alwaysWhileBlocked() {
        XCTAssertTrue(AgeGate.shouldAsk(isBlocked: true, storefront: "TWN", askedThisVersion: true))
        XCTAssertTrue(AgeGate.shouldAsk(isBlocked: true, storefront: nil, askedThisVersion: true))
    }

    // MARK: - What the answer does

    func testRange_under18Blocks_18Clears() {
        for lower in [nil, 13, 16, 17] as [Int?] {
            XCTAssertTrue(AgeGate.isBlocked(after: .range(lowerBound: lower), wasBlocked: false), "\(String(describing: lower))")
        }
        for wasBlocked in [true, false] {
            XCTAssertFalse(AgeGate.isBlocked(after: .range(lowerBound: 18), wasBlocked: wasBlocked))
        }
    }

    func testNoAnswer_changesNothing() {
        XCTAssertFalse(AgeGate.isBlocked(after: .unknown, wasBlocked: false))
        XCTAssertTrue(AgeGate.isBlocked(after: .unknown, wasBlocked: true))
    }

    // MARK: - The engine refuses for every entry point

    func testEngine_blocked_throwsAgeRestricted() async throws {
        let engine = RoastEngine(fm: nil, isAgeBlocked: { true })
        do {
            _ = try await engine.generateDetailed(situation: "My roommate never does the dishes.", style: style(), locale: Locale(identifier: "en_US"))
            XCTFail("expected ageRestricted")
        } catch RoastError.ageRestricted {}
    }

    func testEngine_notBlocked_generatesAsBefore() async throws {
        let engine = RoastEngine(fm: nil, isAgeBlocked: { false })
        let out = try await engine.generateDetailed(situation: "My roommate never does the dishes.", style: style(), locale: Locale(identifier: "en_US"))
        XCTAssertEqual(out.provenance, .curated)
        XCTAssertFalse(out.texts.isEmpty)
    }

    // MARK: - The words

    /// The store rating is 18+, so the in-app page must not say 17.
    func testCopy_says18InEveryLanguage() throws {
        for language in ["en", "zh-Hant", "zh-Hans", "ja"] {
            let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("Shared/\(language).lproj/Localizable.strings")
            let strings = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in ["ageGate.body", "ageGate.confirm", "ageGate.blocked.title", "ageGate.blocked.body"] {
                let text = try XCTUnwrap(strings[key], "\(language) \(key)")
                XCTAssertTrue(text.contains("18"), "\(language) \(key)")
                XCTAssertFalse(text.contains("17"), "\(language) \(key)")
            }
            for key in ["ageGate.blocked.help", "ageGate.blocked.retry", "settings.subscription.manage"] {
                XCTAssertNotNil(strings[key], "\(language) \(key)")
            }
        }
    }
}
