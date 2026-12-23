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
                ContentUnavailableView {
                    Label("ageGate.blocked.title", systemImage: "hand.raised")
                } description: {
                    Text("ageGate.blocked.body")
                } actions: {
                    Button("ageGate.blocked.retry") { trigger += 1 }
                        .buttonStyle(.borderedProminent)
                    // The way out for an adult Apple reports as under 18: on
                    // iPhone this screen also covers Settings.
                    Link("settings.support", destination: URL(string: "https://jasonyeyuhe.github.io/RoastMate/support.html")!)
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
}

/// iOS 26 / macOS 26 only; older systems have no age signal to ask for.
@available(iOS 26.0, macOS 26.0, *)
private struct AgeSignalRequest: View {
    let trigger: Int
    @Binding var isBlocked: Bool
    @Environment(\.requestAgeRange) private var requestAgeRange
    @Environment(\.scenePhase) private var scenePhase
    @State private var handledTrigger: Int?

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
        handledTrigger = trigger
        Task { await refresh() }
    }

    private func refresh() async {
        let defaults = AgeGate.defaults
        // After the self-declaration, so Apple's sheet never meets onboarding's.
        guard !AppLaunchEnvironment.isUITest,
              defaults.bool(forKey: AgeGate.confirmedKey) else { return }

        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        var ask = AgeGate.shouldAsk(
            isBlocked: isBlocked,
            storefront: await Storefront.current?.countryCode,
            askedThisVersion: defaults.string(forKey: AgeGate.askedVersionKey) == version
        )
        if !ask, #available(iOS 26.4, macOS 26.4, *) {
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
            // Offline or no Apple Account: nobody was asked, so try again next time.
            if #available(iOS 27.0, macOS 27.0, *), let error = error as? AgeRangeService.Error,
               error == .network || error == .invalidAccount { return }
        }
        defaults.set(version, forKey: AgeGate.askedVersionKey)
        isBlocked = AgeGate.isBlocked(after: signal, wasBlocked: isBlocked)
    }
}
