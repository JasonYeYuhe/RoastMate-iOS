import DeclaredAgeRange
import StoreKit
import SwiftUI

extension View {
    /// Shows a blocked screen instead of the content while the last age signal
    /// said under 18, and asks for a new one each time `trigger` changes. The
    /// content never waits for the answer: without the entitlement the call
    /// can hang, and an outage must not lock an adult out.
    func ageSignalGate(trigger: Binding<Int>) -> some View {
        modifier(AgeSignalGate(trigger: trigger))
    }
}

private struct AgeSignalGate: ViewModifier {
    @Binding var trigger: Int
    @AppStorage(AgeGate.blockedKey, store: AgeGate.defaults) private var isBlocked = false

    func body(content: Content) -> some View {
        Group {
            if isBlocked {
                // Scrolls at the largest text sizes, so the buttons stay reachable.
                ViewThatFits(in: .vertical) {
                    blockedScreen
                    ScrollView { blockedScreen }
                }
            } else {
                content
            }
        }
        .background {
            if #available(iOS 26.0, macOS 26.0, *) {
                AgeSignalRequest(trigger: trigger, isBlocked: $isBlocked)
            }
        }
    }

    private var blockedScreen: some View {
        ContentUnavailableView {
            Label("ageGate.blocked.title", systemImage: "hand.raised")
        } description: {
            VStack(spacing: 12) {
                Text("ageGate.blocked.body")
                // Apple repeats its last answer until the person resets it
                // there, so "Check again" alone may change nothing.
                Text("ageGate.blocked.help")
            }
        } actions: {
            VStack(spacing: 16) {
                Button("ageGate.blocked.retry") { trigger += 1 }
                    .buttonStyle(.borderedProminent)
                // On iPhone this screen also covers Settings.
                Link("settings.support", destination: URL(string: "https://jasonyeyuhe.github.io/RoastMate/support.html")!)
                Link("settings.subscription.manage", destination: URL(string: "https://apps.apple.com/account/subscriptions")!)
            }
        }
        .padding(.horizontal)
    }
}

/// iOS 26 / macOS 26 only; older systems have no age signal to ask for.
@available(iOS 26.0, macOS 26.0, *)
private struct AgeSignalRequest: View {
    let trigger: Int
    @Binding var isBlocked: Bool
    @Environment(\.requestAgeRange) private var requestAgeRange
    @Environment(\.scenePhase) private var scenePhase
    @State private var handledTrigger: Int?
    /// A second Mac window must not ask while the first is still waiting.
    @MainActor private static var isAsking = false

    var body: some View {
        Color.clear
            .onChange(of: scenePhase, initial: true) { refreshOnce() }
            .onChange(of: trigger) { refreshOnce() }
    }

    /// Once per trigger, and only when the scene is active: at a cold launch
    /// it cannot present Apple's sheet before that. Not `.task(id:)`: the sheet
    /// may make the scene inactive, which would cancel the request and ask again.
    private func refreshOnce() {
        guard scenePhase == .active, handledTrigger != trigger else { return }
        let isFirst = handledTrigger == nil
        handledTrigger = trigger
        Task { await refresh(tapped: !isFirst) }
    }

    private func refresh(tapped: Bool) async {
        let defaults = AgeGate.defaults
        // After the self-declaration, so Apple's sheet never meets onboarding's.
        guard !AppLaunchEnvironment.isUITest,
              defaults.bool(forKey: AgeGate.confirmedKey),
              // "Check again" always asks: a call that hangs must not disable it.
              (tapped && isBlocked) || !Self.isAsking else { return }
        Self.isAsking = true
        defer { Self.isAsking = false }

        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        let askedThisVersion = defaults.string(forKey: AgeGate.askedVersionKey) == version
        var ask = AgeGate.shouldAsk(
            isBlocked: isBlocked,
            storefront: await Storefront.current?.countryCode,
            askedThisVersion: askedThisVersion
        )
        // Once per version here too: each request covers the app for a moment,
        // and in the US this flag is set at every launch.
        if !ask, !askedThisVersion, #available(iOS 26.4, macOS 26.4, *) {
            ask = (try? await AgeRangeService.shared.requiredRegulatoryFeatures
                .contains(.declaredAgeRangeRequired)) ?? false
        }
        guard ask else { return }

        var signal = AgeGate.Signal.unknown
        do {
            if case .sharing(let range) = try await requestAgeRange(ageGates: AgeGate.minimumAge) {
                signal = .range(lowerBound: range.lowerBound)
            }
        } catch {
            // Offline or no Apple Account: nobody was asked, so try again at the
            // next launch. Before iOS 27 no error says so, and the same error
            // can mean the person won't share: one retry per version there.
            if #available(iOS 27.0, macOS 27.0, *) {
                if let error = error as? AgeRangeService.Error,
                   error == .network || error == .invalidAccount { return }
            } else if defaults.string(forKey: AgeGate.failedVersionKey) != version {
                defaults.set(version, forKey: AgeGate.failedVersionKey)
                return
            }
        }
        defaults.set(version, forKey: AgeGate.askedVersionKey)
        isBlocked = AgeGate.isBlocked(after: signal, wasBlocked: isBlocked)
    }
}
