import Foundation

final class NewsService {
    private let clientProvider: SupabaseClientProvider

    init(clientProvider: SupabaseClientProvider) {
        self.clientProvider = clientProvider
    }

    func fetchNews(for politicianID: UUID) async throws -> [NewsItem] {
        []
    }
}
