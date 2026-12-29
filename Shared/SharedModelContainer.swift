import Foundation
import SwiftData
import os.log

/// Shared SwiftData container. Each target (iOS, watchOS, macOS) keeps its
/// own local store; nothing syncs. Up to 1.9.2 the store asked for CloudKit,
/// but the schema was never deployed to production, so every App Store build
/// tried and failed. The Share extension does not use SwiftData (it relays
/// input via Handoff).
enum SharedModelContainer {
    /// App Group is still defined here so non-SwiftData consumers (Keychain
    /// for SIWA tokens) can reference it. Not used for the model store.
    static let appGroupIdentifier = "group.yyh.roastmate.app"

    static let modelContainer: ModelContainer = {
        let schema = Schema([
            RoastSession.self,
            GeneratedRoast.self,
            SavedSituation.self,
            UserSettings.self,
            SituationThread.self,
            CreditLedgerEntry.self,
            EchoTranscriptRecord.self,
            EchoMessageRecord.self
        ])
        // Name and place are the ones 1.9.2 used: the store must open where it is.
        let config = ModelConfiguration("RoastMate", schema: schema, cloudKitDatabase: .none)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            let logger = Logger(subsystem: "yyh.roastmate.app", category: "ModelContainer")
            logger.error("Failed to create ModelContainer: \(error.localizedDescription)")
            // Last-ditch fallback so the app at least launches in a usable
            // state for diagnostics.
            do {
                return try ModelContainer(
                    for: schema, configurations: [ModelConfiguration(schema: schema, cloudKitDatabase: .none)])
            } catch {
                fatalError("Failed to create ModelContainer: \(error)")
            }
        }
    }()
}
