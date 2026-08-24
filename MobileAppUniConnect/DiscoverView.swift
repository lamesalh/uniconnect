import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject private var firestoreService: FirestoreService
    @EnvironmentObject private var deviceStore: DeviceStore

    @State private var query = ""
    @State private var selectedCategory = "All"

    private var societies: [SocietySummary] { firestoreService.societies }
    private var categories: [String] { ["All"] + Array(Set(societies.map(\.category))).sorted() }

    private var filtered: [SocietySummary] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return societies.filter { s in
            let catOk = selectedCategory == "All" || s.category == selectedCategory
            let textOk = q.isEmpty
                || s.name.localizedCaseInsensitiveContains(q)
                || s.category.localizedCaseInsensitiveContains(q)
            return catOk && textOk
        }
    }

    var body: some View {
        List {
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
                        "No matches",
                        systemImage: "magnifyingglass",
                        description: Text("Try search or “All”.")
                    )
                } else {
                    ForEach(filtered) { item in
                        NavigationLink {
                            SocietyDetailScreen(
                                society: item,
                                isJoined: deviceStore.isJoined(societyId: item.id),
                                onToggleJoin: { deviceStore.toggleJoined(societyId: item.id) }
                            )
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.name).font(.headline)
                                    Spacer(minLength: 8)
                                    if deviceStore.isJoined(societyId: item.id) {
                                        Text("Member").font(.caption.weight(.semibold)).foregroundStyle(.green)
                                    }
                                }
                                Text(item.shortDescription)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text("\(item.memberCount) members · \(item.upcomingEvents) events")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                            .cardChrome()
                            .padding(.vertical, 2)
                        }
                    }
                }
            } header: { Text("Societies") }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Societies")
        .searchable(text: $query, prompt: "Search")
    }
}

struct SocietyDetailScreen: View {
    let society: SocietySummary
    let isJoined: Bool
    let onToggleJoin: () -> Void

    var body: some View {
        List {
            Section {
                Text(society.name).font(.title3.weight(.semibold))
                Text(society.shortDescription).font(.body)
            }
            Section("Details") {
                Label(society.category, systemImage: "tag")
                Label("\(society.memberCount) members", systemImage: "person.3")
                Label("\(society.upcomingEvents) events", systemImage: "calendar")
            }
            Section {
                Button(isJoined ? "Leave" : "Join") { onToggleJoin() }
                    .foregroundStyle(isJoined ? .red : Theme.accent)
            } footer: {
                Text("Join state is synced to your Firestore user profile.")
                    .font(.caption)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Society")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    MainTabView()
        .environmentObject(FirestoreService())
        .environmentObject(DeviceStore())
        .environment(AppState())
}
