import SwiftUI

struct PoliticianListView: View {
    @Environment(AppEnvironment.self) private var environment
    @State private var politicians: [Politician] = []
    @State private var filters = PoliticianFilters()
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section {
                FilterSortBar(filters: $filters, availableStates: availableStates)
            }
            .listRowBackground(AppTheme.surface)

            Section {
                if isLoading {
                    ProgressView()
                } else if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                } else {
                    ForEach(politicians) { politician in
                        NavigationLink(value: politician.id) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(politician.name).font(.headline)
                                Text(politician.role).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
                                IdeologyMeterView(score: politician.expertScore)
                            }
                            .padding(.vertical, 6)
                        }
                        .listRowBackground(AppTheme.surface)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.groupedCanvas)
        .listStyle(.insetGrouped)
        .navigationTitle("RottenPotatoes")
        .navigationDestination(for: UUID.self) { politicianID in
            PoliticianDetailView(politicianID: politicianID)
        }
        .task(id: filters) {
            await loadPoliticians()
        }
    }

    private var availableStates: [String] {
        Array(Set(politicians.compactMap(\.state))).sorted()
    }

    private func loadPoliticians() async {
        isLoading = true
        errorMessage = nil
        do {
            politicians = try await environment.politicianService.fetchPoliticians(filters: filters)
        } catch {
            errorMessage = "Failed to load politicians."
        }
        isLoading = false
    }
}
