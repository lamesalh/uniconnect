// Home screen: List + ForEach from the List lab, filters with @State, RSVPs saved with UserDefaults.

import MapKit
import SwiftUI

struct HomeView: View {
    @Environment(JSONCatalog.self) private var catalog

    @State private var selectedCategory = "All"
    @State private var rsvpEventIds: Set<String> = []

    private var events: [EventItem] {
        catalog.events
    }

    private var categories: [String] {
        ["All"] + Array(Set(events.map(\.category))).sorted()
    }

    private var filteredEvents: [EventItem] {
        guard selectedCategory != "All" else { return events }
        return events.filter { $0.category == selectedCategory }
    }

    var body: some View {
        List {
            if let notice = catalog.loadNotice {
                Section {
                    Text(notice)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        HomeStatCard(
                            symbol: "calendar.badge.clock",
                            title: "Upcoming",
                            value: "\(filteredEvents.count)"
                        )
                        HomeStatCard(
                            symbol: "checkmark.circle",
                            title: "RSVP",
                            value: "\(rsvpEventIds.count)"
                        )
                    }

                    HStack(spacing: 10) {
                        quickActionButton(title: "Campus", symbol: "building.2")
                        quickActionButton(title: "Academic", symbol: "book")
                        quickActionButton(title: "Sport", symbol: "figure.run")
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Overview")
            }

            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { category in
                            CategoryChip(
                                title: category,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                Text("Filter")
            }

            Section {
                ForEach(filteredEvents) { event in
                    NavigationLink {
                        EventDetailView(
                            event: event,
                            isRSVPed: rsvpEventIds.contains(event.id)
                        ) {
                            toggleRSVP(for: event.id)
                        }
                    } label: {
                        EventRow(
                            event: event,
                            isRSVPed: rsvpEventIds.contains(event.id)
                        )
                        .cardChrome()
                        .padding(.vertical, 3)
                    }
                }
            } header: {
                Text("Upcoming")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            rsvpEventIds = SavedItemsStore.loadRsvpEventIds()
        }
        .refreshable {
            catalog.reloadFromBundle()
        }
    }

    private func quickActionButton(title: String, symbol: String) -> some View {
        Button {
            selectedCategory = title
        } label: {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Theme.groupedSurface())
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func toggleRSVP(for eventId: String) {
        if rsvpEventIds.contains(eventId) {
            rsvpEventIds.remove(eventId)
        } else {
            rsvpEventIds.insert(eventId)
        }
        SavedItemsStore.saveRsvpEventIds(rsvpEventIds)
    }
}

private struct EventRow: View {
    let event: EventItem
    let isRSVPed: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(event.title)
                        .font(.headline)
                    Text(event.societyName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack {
                        Label(event.dateSummary, systemImage: "clock")
                        Spacer(minLength: 0)
                        Label(event.locationSummary, systemImage: "mappin.and.ellipse")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                if isRSVPed {
                    Text("RSVP")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

private struct HomeStatCard: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text(value)
                .font(.title3.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardChrome()
    }
}

private struct EventDetailView: View {
    let event: EventItem
    let isRSVPed: Bool
    let onToggleRSVP: () -> Void

    private var seatsRemaining: Int {
        event.attendeeLimit - event.currentAttendees
    }

    var body: some View {
        List {
            Section("Overview") {
                VStack(alignment: .leading, spacing: 10) {
                    Text(event.title)
                        .font(.title3.weight(.semibold))
                    Text(event.societyName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(event.details)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }

            Section("Details") {
                Label(event.dateSummary, systemImage: "clock")
                Label(event.locationSummary, systemImage: "mappin.and.ellipse")
                Label("\(seatsRemaining) seats remaining", systemImage: "person.2")
            }

            if let coordinate = event.coordinate {
                Section("Map") {
                    Map(initialPosition: .region(
                        MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012)
                        )
                    )) {
                        Annotation(event.title, coordinate: coordinate) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    .frame(height: 168)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text("Pin uses latitude/longitude from events.json (maps lab style).")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button(isRSVPed ? "Cancel RSVP" : "RSVP to Event") {
                    onToggleRSVP()
                }
                .foregroundStyle(isRSVPed ? .red : Theme.accent)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
}
