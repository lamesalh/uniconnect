// Map tab: pins for every event that has coordinates, plus optional user location when permission is granted.

import MapKit
import SwiftUI

struct MapBrowseView: View {
    @Environment(JSONCatalog.self) private var catalog
    @Environment(CampusLocationManager.self) private var locationManager

    @State private var position: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 52.954, longitude: -1.154),
            span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04)
        )
    )

    private var mappedEvents: [EventItem] {
        catalog.events.filter { $0.coordinate != nil }
    }

    var body: some View {
        List {
            if !locationManager.statusMessage.isEmpty {
                Section {
                    Text(locationManager.statusMessage)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Map(position: $position) {
                    if let coord = locationManager.lastLocation?.coordinate {
                        Annotation("You", coordinate: coord) {
                            Image(systemName: "location.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.blue)
                                .background(Circle().fill(.white.opacity(0.9)))
                        }
                    }
                    ForEach(mappedEvents) { event in
                        if let coordinate = event.coordinate {
                            Annotation(event.title, coordinate: coordinate) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(Theme.accent)
                            }
                        }
                    }
                }
                .frame(minHeight: 260)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Button("Update my location") {
                    locationManager.refreshLocation()
                    if let c = locationManager.lastLocation?.coordinate {
                        position = .region(
                            MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
                        )
                    }
                }
            } header: {
                Text("Campus events")
            } footer: {
                Text("Approximate pin positions for demo — align with your coursework map lab.")
                    .font(.caption)
            }

            Section("Events on the map") {
                ForEach(mappedEvents) { event in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(event.title)
                            .font(.headline)
                        Text(event.locationSummary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Map")
        .onAppear {
            locationManager.refreshLocation()
        }
    }
}
