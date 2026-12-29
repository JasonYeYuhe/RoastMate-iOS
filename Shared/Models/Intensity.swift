import Foundation

/// How aggressive the generator should be. Independent from `RoastMode`
/// (which controls *what kind* of generation: reply / translate / argument /
/// etc.). Any mode can be invoked at any intensity.
///
/// Tier policy (enforced at the call-site, not by this enum):
/// - `.calm`, `.sharp` and `.vent` are free-tier (`.vent` since v1.6.0).
/// - `.savage` and `.feral` require Pro (`requiresPro`).
/// - `.feral` and `.vent` produce private drafts that
///   we intentionally never advertise as sendable messages. A second LLM
///   call (`RoastEngine.rewriteAsSendable`) converts a private draft into a
///   Sendable Reply when the user explicitly asks for it.
enum Intensity: String, Codable, CaseIterable, Sendable {
    case calm
    case sharp
    case savage
    /// Pro-only private rage draft. Profanity unlocked; universal safety
    /// rules (no slurs, no threats, no sexual content, no identity attacks)
    /// still apply. It is intentionally not sendable as-is.
    case feral
    case vent

    /// Order of the chips. Free modes first: Vent, the app's main free mode,
    /// used to sit last, off screen behind the two locked ones.
    static let displayOrder: [Intensity] = [.sharp, .vent, .calm, .savage, .feral]

    /// Default intensity for legacy sessions that pre-date this field.
    static var legacyDefault: Intensity { .sharp }

    /// The intensity a fresh generator starts on, before the user picks one.
    /// Sharp is written by Apple's on-device model; on a device without it
    /// (iOS 18, no Apple Intelligence, AI off) Sharp can only return curated
    /// examples, so a first session there used to start on canned text. Vent
    /// is free and writes from what the user typed through the consented
    /// cloud (the consent sheet still runs first). (1.7.1)
    static func firstSessionDefault(onDeviceModelAvailable: Bool) -> Intensity {
        onDeviceModelAvailable ? .sharp : .vent
    }

    /// True when this intensity should produce a private draft instead of an
    /// immediately-sendable reply. The UI must label these clearly as "for
    /// yourself only" and surface a rewrite-as-sendable action.
    var isPrivateDraft: Bool {
        self == .feral || self == .vent
    }

    /// Backward-compatible semantic helper used by older call sites/tests.
    var isVent: Bool { self == .vent }

    /// True when this intensity requires Pro entitlement.
    var requiresPro: Bool {
        switch self {
        // v1.6: Vent is free. It is what the app is named for (帮你骂), and on
        // any iPhone without Apple's on-device model it is the ONLY free path to
        // real, input-specific output — Calm/Sharp there are curated examples.
        // Before this, a free user on such a phone never saw a single real
        // generation. Vent stays metered by credits and still requires the
        // explicit 5.1.2(i) cloud consent, which already covers it by name.
        case .calm, .sharp, .vent: return false
        case .savage, .feral: return true
        }
    }

    /// Localization key for the user-facing chip label.
    var displayKey: String {
        switch self {
        case .calm: return "intensity.calm.name"
        case .sharp: return "intensity.sharp.name"
        case .savage: return "intensity.savage.name"
        case .feral: return "intensity.feral.name"
        case .vent: return "intensity.vent.name"
        }
    }

    /// Localization key for a short blurb under the chip.
    var blurbKey: String {
        switch self {
        case .calm: return "intensity.calm.blurb"
        case .sharp: return "intensity.sharp.blurb"
        case .savage: return "intensity.savage.blurb"
        case .feral: return "intensity.feral.blurb"
        case .vent: return "intensity.vent.blurb"
        }
    }

    /// Localized name resolved against the in-app selected language.
    var displayName: String {
        AppLocalization.string(displayKey)
    }

    var blurb: String {
        AppLocalization.string(blurbKey)
    }
}

/// What sort of result a `GeneratedRoast` represents. Pre-Intensity sessions
/// only used `normalRoast`; the new flow distinguishes between an
/// intentionally rough "vent draft" and the cleaned-up "sendable reply"
/// produced by a second-pass rewrite.
enum GeneratedRoastKind: String, Codable, Sendable {
    case normalRoast
    case ventDraft
    case sendableReply
    case rewrite

    static var legacyDefault: GeneratedRoastKind { .normalRoast }

    /// True if this output should be labelled "for yourself only" in the UI
    /// and accompanied by a rewrite-as-sendable button.
    var isPrivateVent: Bool { self == .ventDraft }

    /// May this output be given an outbound share affordance — the system
    /// share sheet, text selection (whose menu carries its own Share), or the
    /// share-as-image card?
    ///
    /// Deliberately an explicit ALLOW-list over an exhaustive switch, not
    /// `!= .ventDraft`: adding a case to this enum should fail to compile
    /// here and force a decision, rather than silently granting the new kind
    /// a share button. Private drafts must never fail open. (v1.3.1)
    var isShareable: Bool {
        switch self {
        case .normalRoast, .sendableReply, .rewrite: return true
        case .ventDraft: return false
        }
    }
}
