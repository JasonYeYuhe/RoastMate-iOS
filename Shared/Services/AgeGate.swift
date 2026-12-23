import Foundation

/// The 18+ gate (1.9.2): the rules, and four device-local values. The app's
/// `AgeSignalGate` is the only code that talks to Apple's Declared Age Range
/// API. The range itself is never stored, logged, counted or sent. Don't move
/// any of this into `UserSettings`: CloudKit syncs that off the device.
enum AgeGate {
    static let minimumAge = 18

    /// The user tapped "I'm 18+" on this device.
    static let confirmedKey = "agegate.confirmed_18"
    /// The app version that last asked for the range (US rule, `shouldAsk`).
    static let askedVersionKey = "agegate.asked_version"
    /// The app version whose first request failed (iOS 26 / macOS 26 only).
    static let failedVersionKey = "agegate.failed_version"
    /// The last range said under 18. In the App Group, so the Share Extension
    /// and the Siri intent honor it through `RoastEngine`.
    static let blockedKey = "agegate.blocked"

    /// One instance, not one per call: `@AppStorage` in a second Mac window
    /// only sees a change made through the same `UserDefaults` object.
    /// (`UserDefaults` is thread-safe but not marked `Sendable`.)
    nonisolated(unsafe) static let defaults =
        UserDefaults(suiteName: "group.yyh.roastmate.app") ?? .standard

    static var isBlocked: Bool { defaults.bool(forKey: blockedKey) }

    enum Signal: Equatable, Sendable {
        /// Apple shared a range. nil = below the lowest gate.
        case range(lowerBound: Int?)
        /// Declined, failed or unavailable: says nothing about the age.
        case unknown
    }

    /// Whether to ask without consulting Apple's "required here" flag: while
    /// blocked (so an 18+ answer lets the person back in), and once per app
    /// version on the US store. The state laws ask developers to request the
    /// signal; Apple has published nothing about California and documents
    /// `isEligibleForAgeFeatures` as false on macOS (read 2026-12-23).
    static func shouldAsk(isBlocked: Bool, storefront: String?, askedThisVersion: Bool) -> Bool {
        isBlocked || (storefront == "USA" && !askedThisVersion)
    }

    /// Only a shared range changes the state: no answer neither blocks a new
    /// person nor unblocks one already known to be under 18.
    static func isBlocked(after signal: Signal, wasBlocked: Bool) -> Bool {
        switch signal {
        case .range(let lowerBound): return (lowerBound ?? 0) < minimumAge
        case .unknown: return wasBlocked
        }
    }
}
