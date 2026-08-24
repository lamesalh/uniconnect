import SwiftUI

struct MainTabView: View {
    @StateObject private var firestoreService = FirestoreService()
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
                Label("What’s on", systemImage: selectedTab == .home ? "calendar.circle.fill" : "calendar.circle")
            }
            .tag(Tab.home)

            NavigationStack {
                DiscoverView()
            }
            .tabItem {
                Label("Societies", systemImage: selectedTab == .discover ? "person.3.fill" : "person.3")
            }
            .tag(Tab.discover)

            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Label("Planner", systemImage: selectedTab == .calendar ? "calendar.badge.clock" : "calendar")
            }
            .tag(Tab.calendar)

            NavigationStack {
                AccountView()
            }
            .tabItem {
                Label("You", systemImage: selectedTab == .account ? "person.crop.circle.fill" : "person.crop.circle")
            }
            .tag(Tab.account)
        }
        .tint(Theme.accent)
        .environmentObject(firestoreService)
        .task {
            firestoreService.reloadCatalog()
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(DeviceStore())
        .environment(AppState())
}
