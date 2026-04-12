// Discover societies: searchable List, NavigationLink to detail, joined IDs in UserDefaults (same pattern as RSVP on Home).

import SwiftUI

struct DiscoverView: View {
    @Environment(JSONCatalog.self) private var catalog

    @State private var query = ""
    @State private var selectedCategory = "All"
    @State private var joinedSocietyIds: Set<UUID> = []

    private var societies: [SocietySummary] {
        catalog.societies
    }

    private var categories: [String] {
        ["All"] + Array(Set(societies.map(\.category))).sorted()
    }

    private var filtered: [SocietySummary] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return societies.filter { item in
            let categoryMatches = selectedCategory == "All" || item.category == selectedCategory
            let textMatches = trimmed.isEmpty
                || item.name.localizedCaseInsensitiveContains(trimmed)
                || item.category.localizedCaseInsensitiveContains(trimmed)
            return categoryMatches && textMatches
        }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing: 12) {
                    DiscoverHighlightCard(
                        symbol: "person.3.fill",
                        title: "Joined",
                        value: "\(joinedSocietyIds.count)"
                    )
                    DiscoverHighlightCard(
                        symbol: "bolt.fill",
                        title: "Matches",
                        value: "\(filtered.count)"
                    )
                }
            } header: {
                Text("Highlights")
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
                Text("Category")
            }

            Section {
                ForEach(filtered) { item in
                    NavigationLink {
                        SocietyDetailView(
                            society: item,
                            isJoined: joinedSocietyIds.contains(item.id)
                        ) {
                            toggleJoin(for: item.id)
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.name)
                                    .font(.headline)
                                Spacer(minLength: 8)
                                if joinedSocietyIds.contains(item.id) {
                                    Text("Joined")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.green)
                                }
                            }
                            Text(item.shortDescription)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            HStack {
                                Text(item.category)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(item.memberCount) members")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                        .cardChrome()
                        .padding(.vertical, 3)
                    }
                }
            } header: {
                Text("Societies")
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Discover")
        .searchable(text: $query, prompt: "Search societies or categories")
        .onAppear {
            joinedSocietyIds = SavedItemsStore.loadJoinedSocietyIds()
        }
    }

    private func toggleJoin(for societyId: UUID) {
        if joinedSocietyIds.contains(societyId) {
            joinedSocietyIds.remove(societyId)
        } else {
            joinedSocietyIds.insert(societyId)
        }
        SavedItemsStore.saveJoinedSocietyIds(joinedSocietyIds)
    }
}

private struct DiscoverHighlightCard: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: symbol)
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

private struct SocietyDetailView: View {
    let society: SocietySummary
    let isJoined: Bool
    let onToggleJoin: () -> Void

    var body: some View {
        List {
            Section("About") {
                VStack(alignment: .leading, spacing: 10) {
                    Text(society.name)
                        .font(.title3.weight(.semibold))
                    Text(society.shortDescription)
                        .font(.body)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 4)
            }

            Section("Society Stats") {
                Label(society.category, systemImage: "tag")
                Label("\(society.memberCount) members", systemImage: "person.3")
                Label("\(society.upcomingEvents) upcoming events", systemImage: "calendar")
            }

            Section {
                Button(isJoined ? "Leave Society" : "Join Society") {
                    onToggleJoin()
                }
                .foregroundStyle(isJoined ? .red : Theme.accent)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Society")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
}
