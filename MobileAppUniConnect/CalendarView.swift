//
//  CalendarView.swift
//  MobileAppUniConnect
//
//  Created by lames on 06/04/2026.
//

import SwiftUI

struct CalendarView: View {
    private let events = EventItem.sampleFeed
    @State private var selectedDate = Date.now

    var body: some View {
        List {
            Section {
                DatePicker(
                    "Selected date",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .labelsHidden()
            } header: {
                Text("Planner")
            }

            Section {
                ForEach(events) { event in
                    NavigationLink {
                        CalendarEventDetailView(event: event)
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
            } header: {
                Text("Scheduled")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Calendar")
    }
}

private struct CalendarEventDetailView: View {
    let event: EventItem

    var body: some View {
        List {
            Section("Event") {
                Text(event.title)
                    .font(.headline)
                Text(event.details)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Section("When and Where") {
                Label(event.dateSummary, systemImage: "clock")
                Label(event.locationSummary, systemImage: "mappin.and.ellipse")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Schedule")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CalendarView()
    }
}
