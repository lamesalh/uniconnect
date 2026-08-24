import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var firestoreService: FirestoreService
    @EnvironmentObject private var deviceStore: DeviceStore

    @AppStorage("welcomeWantsReminders") private var wantsReminders = false
    @AppStorage("welcomeWantsSocietyAlerts") private var wantsSocietyHighlights = true

    @State private var selectedCategory = "All"

    private var joinedSocieties: [SocietySummary] {
        firestoreService.societies.filter { deviceStore.isJoined(societyId: $0.id) }
    }

    private var events: [EventItem] { firestoreService.events }
    private var categories: [String] { ["All"] + Array(Set(events.map(\.category))).sorted() }
    private var filtered: [EventItem] {
        selectedCategory == "All" ? events : events.filter { $0.category == selectedCategory }
    }

    var body: some View {
        List {
            if wantsReminders, !deviceStore.rsvpEventIds.isEmpty {
                Section {
                    Label {
                        Text("You’re down for \(deviceStore.rsvpEventIds.count) \(deviceStore.rsvpEventIds.count == 1 ? "event" : "events") — check dates in the list.")
                    } icon: {
                        Image(systemName: "bell")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                } header: {
                    Text("Reminders")
                }
            }

            if wantsSocietyHighlights, !joinedSocieties.isEmpty {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(joinedSocieties) { society in
                                NavigationLink {
                                    SocietyDetailScreen(
                                        society: society,
                                        isJoined: true,
                                        onToggleJoin: { deviceStore.toggleJoined(societyId: society.id) }
                                    )
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(society.name)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)
                                            .lineLimit(2)
                                        Text("\(society.upcomingEvents) events")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding(12)
                                    .frame(width: 160, alignment: .leading)
                                    .background(Theme.groupedSurface())
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Your societies")
                } footer: {
                    Text("Turn this off in Welcome or Account if you want a calmer Home.")
                        .font(.caption)
                }
            }

            if let notice = firestoreService.loadNotice {
                Section { Text(notice).font(.footnote).foregroundStyle(.secondary) }
            }

            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { cat in
                            FilterPill(title: cat, isSelected: selectedCategory == cat) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: { Text("Category") }

            Section {
                if filtered.isEmpty {
                    ContentUnavailableView(
                        "Nothing here",
                        systemImage: "calendar",
                        description: Text("Try another category.")
                    )
                } else {
                    ForEach(filtered) { event in
                        NavigationLink {
                            EventDetailScreen(event: event)
                        } label: {
                            EventRow(event: event, isRSVPed: deviceStore.isRSVPed(eventId: event.id))
                                .cardChrome()
                                .padding(.vertical, 2)
                        }
                    }
                }
            } header: { Text("Events") }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("What’s on")
        .navigationBarTitleDisplayMode(.large)
        .refreshable { firestoreService.reloadCatalog() }
    }
}

private struct EventRow: View {
    let event: EventItem
    let isRSVPed: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title).font(.headline)
                    Text(event.societyName).font(.subheadline).foregroundStyle(.secondary)
                    HStack {
                        Label(event.dateSummary, systemImage: "clock")
                        Spacer(minLength: 0)
                        Label(event.locationSummary, systemImage: "mappin.and.ellipse")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                if isRSVPed {
                    Text("Going").font(.caption.weight(.semibold)).foregroundStyle(.green)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    MainTabView()
        .environmentObject(FirestoreService())
        .environmentObject(DeviceStore())
        .environment(AppState())
}
