import SwiftUI

struct PoliticianDetailView: View {
    @Environment(AppEnvironment.self) private var environment
    let politicianID: UUID

    @State private var politician: Politician?
    @State private var actions: [ActionRecord] = []
    @State private var newsItems: [NewsItem] = []
    @State private var myRating: Double = 0
    @State private var isLoading = false
    @State private var isSubmittingRating = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let politician {
                    AppPanel(title: "Profile") {
                        Text(politician.name).font(.largeTitle).fontWeight(.bold)
                        Text("\(politician.role) • \(politician.party.rawValue.capitalized)")
                            .foregroundStyle(AppTheme.secondaryText)
                        Text(politician.bio ?? "No biography available yet.")
                            .font(.body)
                    }

                    AppPanel(title: "Expert Score") {
                        IdeologyMeterView(score: politician.expertScore)
                    }

                    AppPanel(title: "Crowd Score") {
                        IdeologyMeterView(score: politician.userScoreAverage)
                        Text("\(politician.userScoreCount) ratings")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }

                    RatingSliderComponent(value: $myRating, isSubmitting: isSubmittingRating) {
                        Task { await submitRating() }
                    }

                    AppPanel(title: "Action History") {
                        ForEach(actions) { action in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(action.title).font(.headline)
                                Text(action.summary).font(.subheadline).foregroundStyle(AppTheme.secondaryText)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                        }
                    }

                    AppPanel(title: "Recent News") {
                        ForEach(newsItems) { item in
                            Link(destination: item.url) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.headline).font(.headline)
                                    Text(item.publisher).font(.caption).foregroundStyle(AppTheme.secondaryText)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                        }
                    }
                } else if isLoading {
                    ProgressView()
                }
            }
            .padding()
        }
        .background(AppTheme.groupedCanvas)
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadDetail() }
    }

    private func loadDetail() async {
        isLoading = true
        async let politicianTask = environment.politicianService.fetchPoliticianDetail(id: politicianID)
        async let actionsTask = environment.politicianService.fetchActions(for: politicianID)
        async let newsTask = environment.newsService.fetchNews(for: politicianID)

        do {
            politician = try await politicianTask
            actions = try await actionsTask
            newsItems = try await newsTask
        } catch {
            politician = nil
        }
        isLoading = false
    }

    private func submitRating() async {
        isSubmittingRating = true
        defer { isSubmittingRating = false }
        _ = try? await environment.ratingService.submitRating(politicianID: politicianID, score: myRating)
        await loadDetail()
    }
}
