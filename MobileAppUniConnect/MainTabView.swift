// Tab bar after login: each tab has its own NavigationStack. JSONCatalog is shared with .environment (from module examples).

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home
    @State private var catalog = JSONCatalog()

    enum Tab: Hashable {
        case home
        case discover
        case calendar
        case account
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: selectedTab == .home ? "house.fill" : "house")
            }
            .tag(Tab.home)

            NavigationStack {
                DiscoverView()
            }
            .tabItem {
                Label("Discover", systemImage: selectedTab == .discover ? "sparkle.magnifyingglass" : "magnifyingglass")
            }
            .tag(Tab.discover)

            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Label("Calendar", systemImage: selectedTab == .calendar ? "calendar.circle.fill" : "calendar")
            }
            .tag(Tab.calendar)

            NavigationStack {
                AccountView()
            }
            .tabItem {
                Label("Account", systemImage: selectedTab == .account ? "person.crop.circle.fill" : "person")
            }
            .tag(Tab.account)
        }
        .tint(Theme.accent)
        .animation(.easeInOut(duration: 0.18), value: selectedTab)
        .environment(catalog)
        .task {
            catalog.reloadFromBundle()
        }
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
}
