import Foundation
import SwiftData
@testable import RoastMate
let url = URL(fileURLWithPath: CommandLine.arguments[1]), step = CommandLine.arguments[2]
let schema = Schema([RoastSession.self, GeneratedRoast.self, SavedSituation.self, UserSettings.self,
                     SituationThread.self, CreditLedgerEntry.self, EchoTranscriptRecord.self, EchoMessageRecord.self])
let config = ModelConfiguration("RoastMate", schema: schema, url: url, cloudKitDatabase: .none)
let c = try ModelContext(ModelContainer(for: schema, configurations: [config]))
@MainActor func n<T: PersistentModel>(_: T.Type) throws -> Int { try c.fetchCount(FetchDescriptor<T>()) }
@MainActor func counts() throws -> [Int] { [try n(RoastSession.self), try n(GeneratedRoast.self), try n(SavedSituation.self), try n(UserSettings.self),
    try n(SituationThread.self), try n(CreditLedgerEntry.self), try n(EchoTranscriptRecord.self), try n(EchoMessageRecord.self)] }
print(step, "before", try counts())
if step == "write" {
    let s = RoastSession(situation: "trial", mode: .roast, styleId: "high_eq", locale: "en_US", intensity: .sharp, isSampleData: false)
    s.results?.append(GeneratedRoast(text: "trial", styleId: "high_eq", locale: "en_US", kind: .normalRoast))
    c.insert(s)
    let first = try c.fetch(FetchDescriptor<UserSettings>()).first
    first?.safeModeEnabled.toggle()
    try c.save()
    print(step, "after", try counts(), "hasChanges", c.hasChanges)
} else {
    let t = try c.fetch(FetchDescriptor<RoastSession>(predicate: #Predicate { $0.situation == "trial" }))
    print("trial rows", t.count, "with result", t.first?.results?.count ?? 0)
}
