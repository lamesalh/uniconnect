//
//  MainTabView.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home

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
                Label("Home", systemImage: "house")
            }
            .tag(Tab.home)

            NavigationStack {
                DiscoverView()
            }
            .tabItem {
                Label("Discover", systemImage: "magnifyingglass")
            }
            .tag(Tab.discover)

            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Label("Calendar", systemImage: "calendar")
            }
            .tag(Tab.calendar)

            NavigationStack {
                AccountView()
            }
            .tabItem {
                Label("Account", systemImage: "person")
            }
            .tag(Tab.account)
        }
        .tint(Theme.accent)
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
}
