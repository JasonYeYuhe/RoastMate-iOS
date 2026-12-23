import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Query private var settingsQuery: [UserSettings]
    @State private var showOnboarding = false
    @State private var ageCheck = 0
    @State private var selection: AppSection = .generator

    private var settings: UserSettings? { settingsQuery.first }

    var body: some View {
        Group {
            #if os(macOS)
            NavigationSplitView {
                sidebar
            } detail: {
                detail
            }
            #else
            TabView(selection: $selection) {
                NavigationStack { RoastGeneratorView() }
                    .tabItem { Label("tab.generator", systemImage: "flame") }
                    .tag(AppSection.generator)

                NavigationStack { ExploreView(onContinueGenerator: { selection = .generator }) }
                    .tabItem { Label("tab.library", systemImage: "books.vertical") }
                    .tag(AppSection.library)

                NavigationStack { HistoryView(onContinueGenerator: { selection = .generator }) }
                    .tabItem { Label("tab.history", systemImage: "clock.arrow.circlepath") }
                    .tag(AppSection.history)

                NavigationStack { SettingsView() }
                    .tabItem { Label("tab.settings", systemImage: "gear") }
                    .tag(AppSection.settings)
            }
            #endif
        }
        .onAppear {
            // A Quick Vent request (Control / Action Button / Siri)
            // routes to the generator tab; the generator drains it.
            if LaunchRouter.shared.hasPendingQuickVent {
                selection = .generator
            }
            // UI-test mode never shows onboarding — screenshots need the
            // main UI immediately, in the forced language.
            if AppLaunchEnvironment.isUITest { return }
            // Device-local, so it also covers everyone who confirmed 17 before
            // 1.9.2, and a first launch, where the settings row is not there yet.
            if !AgeGate.defaults.bool(forKey: AgeGate.confirmedKey) {
                showOnboarding = true
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Control tapped while the app was already backgrounded.
            if phase == .active, LaunchRouter.shared.hasPendingQuickVent {
                selection = .generator
            }
        }
        .sheet(isPresented: $showOnboarding, onDismiss: { ageCheck += 1 }) {
            // Seen it before 1.9.2: only the age page, which now says 18.
            OnboardingView(isPresented: $showOnboarding, startPage: settings?.hasSeenOnboarding == true ? 3 : 0)
                .interactiveDismissDisabled(true)
        }
        .onContinueUserActivity(HandoffActivity.typeRoastSession) { activity in
            if let payload = HandoffActivity.ContinuationPayload(from: activity.userInfo) {
                HandoffStore.shared.pending = payload
                selection = .generator
            }
        }
        .ageSignalGate(trigger: $ageCheck)
    }

    #if os(macOS)
    private var sidebar: some View {
        List(selection: $selection) {
            Label("tab.generator", systemImage: "flame").tag(AppSection.generator)
            Label("tab.library", systemImage: "books.vertical").tag(AppSection.library)
            Label("tab.history", systemImage: "clock.arrow.circlepath").tag(AppSection.history)
            Label("tab.settings", systemImage: "gear").tag(AppSection.settings)
        }
        .frame(minWidth: 180)
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .generator: RoastGeneratorView()
        case .library:   ExploreView()
        case .history:   HistoryView(onContinueGenerator: { selection = .generator })
        case .settings:  SettingsView()
        }
    }
    #endif
}

enum AppSection: Hashable, Sendable {
    case generator, library, history, settings
}
