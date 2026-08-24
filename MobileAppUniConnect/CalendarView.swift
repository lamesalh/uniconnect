import SwiftUI

struct CalendarView: View {
    @EnvironmentObject private var firestoreService: FirestoreService
    @State private var selectedDate = Date.now
    @State private var didPickInitialDay = false

    private var events: [EventItem] { firestoreService.events }

    private var eventsOnSelectedDay: [EventItem] {
        let cal = Calendar.current
        let dayStart = cal.startOfDay(for: selectedDate)
        return events.filter { ev in
            guard let d = ev.plannerDay else { return false }
            return cal.isDate(d, inSameDayAs: dayStart)
        }
    }

    var body: some View {
        List {
            Section {
                DatePicker(
                    "Pick a day",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
            } header: {
                Text("Calendar")
            } footer: {
                Text("Only shows events that include a calendar date from Firestore.")
                    .font(.caption)
            }

            Section {
                if eventsOnSelectedDay.isEmpty {
                    ContentUnavailableView(
                        "No events",
                        systemImage: "calendar",
                        description: Text("Try another day, or pull to refresh on What’s on.")
                    )
                } else {
                    ForEach(eventsOnSelectedDay) { event in
                        NavigationLink {
                            EventDetailScreen(event: event)
                        } label: {
                            HStack(alignment: .top, spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(event.dateSummary)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                    Text(event.title)
                                        .font(.headline)
                                    Text(event.societyName)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            } header: {
                Text("On this day")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Planner")
        .onAppear {
            guard !didPickInitialDay, !events.isEmpty else { return }
            didPickInitialDay = true
            let cal = Calendar.current
            let today = cal.startOfDay(for: Date())
            let hasToday = events.contains { ev in
                guard let d = ev.plannerDay else { return false }
                return cal.isDate(d, inSameDayAs: today)
            }
            if !hasToday, let first = events.compactMap(\.plannerDay).min() {
                selectedDate = first
            }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(FirestoreService())
        .environmentObject(DeviceStore())
        .environment(AppState())
}
