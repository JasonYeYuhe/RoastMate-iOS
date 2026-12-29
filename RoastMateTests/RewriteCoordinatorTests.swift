import SwiftData
import XCTest
@testable import RoastMate

/// Validates the historical-rewrite path used by HistorySessionDetailView
/// and ThreadDetailView. The core invariant: a rewrite triggered from
/// History must append the new sendable reply to the SAME session the
/// vent draft lives in — never create a new session.
///
/// A fake model stands in for Apple's, so the texts are fixed.
@MainActor
final class RewriteCoordinatorTests: XCTestCase {
    func testRewriteAppendsToExistingSessionInsteadOfCreatingNew() async throws {
        let context = try makeContext()
        let session = HistoryService.saveSession(
            situation: "Boss reassigned my project at 5pm Friday.",
            mode: .roast,
            styleId: "high_eq",
            locale: Locale(identifier: "en_US"),
            variants: ["This is absolutely ridiculous timing."],
            context: context,
            isPro: true,
            intensity: .vent
        )
        let draft = try XCTUnwrap(session.results?.first)
        XCTAssertEqual(draft.kind, .ventDraft)

        let beforeSessionCount = try context.fetch(FetchDescriptor<RoastSession>()).count
        XCTAssertEqual(beforeSessionCount, 1)

        let reply = try await RewriteCoordinator.rewriteAsSendable(
            draft: draft,
            session: session,
            context: context,
            locale: Locale(identifier: "en_US"),
            engine: engine("Please tell me before you change my work.")
        )

        // The coordinator must return the newly-persisted sendable reply,
        // not nil — there was no prior pairing on this session.
        let appended = try XCTUnwrap(reply, "Rewrite should return the appended sendable reply.")
        XCTAssertEqual(appended.kind, .sendableReply)
        XCTAssertEqual(appended.sourceVentDraftId, draft.id,
                       "Sendable reply must link back to its source vent draft.")

        // Critical invariant: still ONE session in the store, just with
        // an extra result row attached.
        let afterSessionCount = try context.fetch(FetchDescriptor<RoastSession>()).count
        XCTAssertEqual(afterSessionCount, 1,
                       "Historical rewrite must not spawn a new RoastSession.")
        XCTAssertEqual(session.results?.count, 2,
                       "Same session now has draft + sendable.")
    }


    func testRewriteWorksForFeralDraftToo() async throws {
        let context = try makeContext()
        let session = HistoryService.saveSession(
            situation: "Coworker reverted my code and lied about it.",
            mode: .roast,
            styleId: "high_eq",
            locale: Locale(identifier: "en_US"),
            variants: ["You absolute snake — keep my code off your dirty paws."],
            context: context,
            isPro: true,
            intensity: .feral
        )
        let draft = try XCTUnwrap(session.results?.first)
        XCTAssertEqual(draft.kind, .ventDraft,
                       "Feral still uses ventDraft kind (sourceIntensity differentiates).")
        XCTAssertEqual(draft.sourceIntensity, .feral)

        let reply = try await RewriteCoordinator.rewriteAsSendable(
            draft: draft,
            session: session,
            context: context,
            locale: Locale(identifier: "en_US"),
            engine: engine("Please tell me before you change my work.")
        )
        let appended = try XCTUnwrap(reply)
        XCTAssertEqual(appended.kind, .sendableReply)
        XCTAssertEqual(appended.sourceVentDraftId, draft.id)
        XCTAssertEqual(session.results?.count, 2)
    }

    /// A reply the user does not like can be drawn again; the first one stays.
    func testRewritingAgainAddsAnotherReply() async throws {
        let context = try makeContext()
        let (session, draft) = try ventSession(context)
        for text in ["Please ask me first.", "Next time, ask me first."] {
            let row = try await RewriteCoordinator.rewriteAsSendable(
                draft: draft, session: session, context: context,
                locale: Locale(identifier: "en_US"), engine: engine(text))
            XCTAssertEqual(row?.text, text)
        }
        XCTAssertEqual((session.results ?? []).filter { $0.kind == .sendableReply }.count, 2)
    }

    /// A curated line never read the draft: show the message, save nothing.
    func testNothingIsSavedWhenTheModelWroteNothing() async throws {
        for engine in [RoastEngine(fm: nil), RoastEngine(fm: FakeFMBackend(fresh: [.languageModelLikeError]))] {
            let context = try makeContext()
            let (session, draft) = try ventSession(context)
            do {
                _ = try await RewriteCoordinator.rewriteAsSendable(
                    draft: draft, session: session, context: context,
                    locale: Locale(identifier: "en_US"), engine: engine)
                XCTFail("a curated line was returned as a rewrite")
            } catch {
                XCTAssertTrue(error is RewriteCoordinator.NothingWritten, "got \(error)")
            }
            XCTAssertEqual(session.results?.count, 1)
        }
    }

    /// Two taps, or the same draft open on two screens: one rewrite.
    func testSecondTapWhileRunningIsIgnored() async throws {
        let context = try makeContext()
        let (session, draft) = try ventSession(context)
        let engine = engine("Please ask me first.")
        let locale = Locale(identifier: "en_US")
        let taps = (0..<2).map { _ in
            Task { @MainActor in
                try await RewriteCoordinator.rewriteAsSendable(
                    draft: draft, session: session, context: context, locale: locale, engine: engine) != nil
            }
        }
        var written = 0
        for tap in taps where try await tap.value { written += 1 }
        XCTAssertEqual(written, 1)
        XCTAssertEqual(session.results?.count, 2)
    }

    func testRewriteSkipsNonVentDraftKinds() async throws {
        let context = try makeContext()
        let session = HistoryService.saveSession(
            situation: "X",
            mode: .roast,
            styleId: "high_eq",
            locale: Locale(identifier: "en_US"),
            variants: ["regular sharp roast"],
            context: context,
            isPro: true,
            intensity: .sharp
        )
        let result = try XCTUnwrap(session.results?.first)
        XCTAssertEqual(result.kind, .normalRoast)

        let outcome = try await RewriteCoordinator.rewriteAsSendable(
            draft: result,
            session: session,
            context: context,
            locale: Locale(identifier: "en_US")
        )
        XCTAssertNil(outcome,
                     "Coordinator must not rewrite non-private-draft kinds.")
        XCTAssertEqual(session.results?.count, 1)
    }

    private func engine(_ text: String) -> RoastEngine {
        RoastEngine(fm: FakeFMBackend(fresh: [.text(text), .text("SAFE")]))
    }

    private func ventSession(_ context: ModelContext) throws -> (RoastSession, GeneratedRoast) {
        let session = HistoryService.saveSession(
            situation: "They changed my slides again.",
            mode: .roast,
            styleId: "high_eq",
            locale: Locale(identifier: "en_US"),
            variants: ["Unbelievable. Again."],
            context: context,
            isPro: true,
            intensity: .vent
        )
        return (session, try XCTUnwrap(session.results?.first))
    }

    private func makeContext() throws -> ModelContext {
        let schema = Schema([
            RoastSession.self,
            GeneratedRoast.self,
            SavedSituation.self,
            UserSettings.self,
            SituationThread.self
        ])
        let config = ModelConfiguration("RewriteCoordinatorTests", schema: schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        return ModelContext(container)
    }
}
