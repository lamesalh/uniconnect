import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(CampusJSON.self) private var catalog
    @Environment(\.modelContext) private var modelContext
    @Query private var rsvpRecords: [EventRSVPRecord]
    @Query private var membershipRows: [SocietyMembershipRecord]

    @AppStorage("welcomeWantsReminders") private var wantsReminders = false
    @AppStorage("welcomeWantsSocietyAlerts") private var wantsSocietyHighlights = true

    @State private var selectedCategory = "All"

    private var rsvpIds: Set<String> { Set(rsvpRecords.map(\.eventId)) }
    private var joinedSocietyIds: Set<UUID> {
        Set(membershipRows.compactMap { UUID(uuidString: $0.societyIdString) })
    }

    private var joinedSocieties: [SocietySummary] {
        catalog.societies.filter { joinedSocietyIds.contains($0.id) }
    }

    private var events: [EventItem] { catalog.events }
    private var categories: [String] { ["All"] + Array(Set(events.map(\.category))).sorted() }
    private var filtered: [EventItem] {
        selectedCategory == "All" ? events : events.filter { $0.category == selectedCategory }
    }

    var body: some View {
        List {
            if wantsReminders, !rsvpIds.isEmpty {
                Section {
                    Label {
                        Text("You’re down for \(rsvpIds.count) \(rsvpIds.count == 1 ? "event" : "events") — check dates in the list.")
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
                                        onToggleJoin: { toggleSocietyJoin(society.id) }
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

            if let notice = catalog.loadNotice {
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
                            EventRow(event: event, isRSVPed: rsvpIds.contains(event.id))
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
        .refreshable { catalog.reloadFromFirestore() }
    }

    private func toggleSocietyJoin(_ societyId: UUID) {
        let key = societyId.uuidString
        if let row = membershipRows.first(where: { $0.societyIdString == key }) {
            modelContext.delete(row)
        } else {
            modelContext.insert(SocietyMembershipRecord(societyIdString: key))
        }
        try? modelContext.save()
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
        .environment(AppState())
        .modelContainer(PreviewDatabase.inMemory)
}
