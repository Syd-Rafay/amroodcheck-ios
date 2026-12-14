import SwiftUI

enum AppTab: Hashable {
    case scan
    case history
    case about
}

@main
struct AmroodCheckApp: App {
    @StateObject private var history = HistoryStore()
    @AppStorage("amroodcheck_seen_walkthrough") private var seenWalkthrough: Bool = false
    @State private var selectedTab: AppTab = .scan
    @State private var openSettingsTrigger: Bool = false

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Theme.paper)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            if !seenWalkthrough {
                WalkthroughView {
                    seenWalkthrough = true
                }
            } else {
                TabView(selection: $selectedTab) {
                    ScanFlowView(
                        selectedTab: $selectedTab,
                        onOpenSettings: {
                            selectedTab = .about
                            openSettingsTrigger = true
                        }
                    )
                    .tabItem {
                        Label("Scan", systemImage: "viewfinder")
                    }
                    .tag(AppTab.scan)

                    HistoryView(selectedTab: $selectedTab)
                        .tabItem {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        .tag(AppTab.history)

                    AboutSettingsView(
                        openSettingsTrigger: $openSettingsTrigger,
                        onReplayWalkthrough: {
                            seenWalkthrough = false
                        }
                    )
                    .tabItem {
                        Label("About", systemImage: "info.circle")
                    }
                    .tag(AppTab.about)
                }
                .tint(Theme.forest)
                .environmentObject(history)
            }
        }
    }
}
