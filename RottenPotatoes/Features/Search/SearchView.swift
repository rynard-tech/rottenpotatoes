import SwiftUI

struct SearchView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var query = ""
    @State private var filters = PoliticianFilters()
    @State private var results: [Politician] = []
    @State private var isLoading = false

    var body: some View {
        List(results) { politician in
            NavigationLink(value: politician.id) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(politician.name).font(.headline)
                    Text(politician.role).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
                }
                .padding(.vertical, 6)
            }
            .listRowBackground(AppTheme.surface)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.groupedCanvas)
        .listStyle(.insetGrouped)
        .searchable(text: $query, prompt: "Search politicians")
        .navigationTitle("Search")
        .navigationDestination(for: UUID.self) { politicianID in
            PoliticianDetailView(politicianID: politicianID)
        }
        .task(id: query) {
            await performSearch()
        }
        .overlay {
            if isLoading {
                ProgressView()
            }
        }
    }

    private func performSearch() async {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            results = []
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let all = try await environment.politicianService.fetchPoliticians(filters: filters)
            results = all.filter { $0.name.localizedCaseInsensitiveContains(query) }
        } catch {
            results = []
        }
    }
}
