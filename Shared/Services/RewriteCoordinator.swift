import Foundation
import SwiftData
import os.log

/// "Make it sendable": rewrites a private draft and adds the result to the
/// SAME session. The one path for the Generator, the tools and both History
/// screens.
@MainActor
enum RewriteCoordinator {

    /// The model wrote nothing usable (or there is no model). Nothing is
    /// saved: a curated line never read the draft, and a saved reply can be
    /// shared.
    struct NothingWritten: LocalizedError {
        var errorDescription: String? { AppLocalization.string("rewrite.fallback.unavailable") }
    }

    /// Drafts being rewritten right now, on any screen.
    private static var running: Set<UUID> = []

    /// Adds one more sendable reply each time it is called. Returns nil when
    /// the row is not a private draft or its rewrite is already running.
    @discardableResult
    static func rewriteAsSendable(
        draft: GeneratedRoast,
        session: RoastSession,
        context: ModelContext,
        locale: Locale,
        engine: RoastEngine = .shared
    ) async throws -> GeneratedRoast? {
        guard draft.kind == .ventDraft, running.insert(draft.id).inserted else { return nil }
        defer { running.remove(draft.id) }
        guard let style = StyleCatalog.shared.style(id: draft.styleId) else { throw NothingWritten() }
        let rewritten = try await engine.rewriteAsSendableDetailed(
            ventDraft: draft.text,
            originalSituation: session.situation,
            style: style,
            locale: locale,
            mode: session.mode
        )
        guard rewritten.provenance == .model else { throw NothingWritten() }
        return HistoryService.appendSendableReply(
            toSession: session,
            sourceVentDraft: draft,
            rewrittenText: rewritten.text,
            context: context
        )
    }
}
