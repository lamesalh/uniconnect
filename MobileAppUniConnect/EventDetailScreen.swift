import MapKit
import SwiftUI

struct EventDetailScreen: View {
    @EnvironmentObject private var firestoreService: FirestoreService
    @EnvironmentObject private var deviceStore: DeviceStore

    let event: EventItem

    private var isRSVPed: Bool { deviceStore.isRSVPed(eventId: event.id) }

    private var seatsLeft: Int { max(0, event.attendeeLimit - event.currentAttendees) }
    private var society: SocietySummary? { firestoreService.society(for: event) }

    var body: some View {
        List {
            Section {
                Text(event.title).font(.title3.weight(.semibold))
                Text("Hosted by \(event.societyName)").foregroundStyle(.secondary)
                Text(event.details).font(.body)
            }

            if let s = society {
                Section("Society") {
                    NavigationLink {
                        SocietyDetailScreen(
                            society: s,
                            isJoined: deviceStore.isJoined(societyId: s.id),
                            onToggleJoin: { deviceStore.toggleJoined(societyId: s.id) }
                        )
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(s.name).font(.headline)
                            Text("\(s.upcomingEvents) events · \(s.memberCount) members")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("When & where") {
                Label(event.dateSummary, systemImage: "clock")
                Label(event.locationSummary, systemImage: "mappin.and.ellipse")
                Label(
                    seatsLeft == 0 ? "Full" : "\(seatsLeft) spots left",
                    systemImage: "person.2"
                )
            }

            if let c = event.coordinate {
                Section("Map") {
                    Map(initialPosition: .region(
                        MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.012, longitudeDelta: 0.012))
                    )) {
                        Annotation(event.title, coordinate: c) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.accent)
                        }
                    }
                    .frame(height: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }

            Section {
                Button(isRSVPed ? "Cancel RSVP" : "RSVP") { deviceStore.toggleRSVP(eventId: event.id) }
                    .foregroundStyle(isRSVPed ? .red : Theme.accent)
            } footer: {
                Text("RSVP is synced to your Firestore user profile.")
                    .font(.caption)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}
