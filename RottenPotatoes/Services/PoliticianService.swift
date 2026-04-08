import Foundation

final class PoliticianService {
    private let clientProvider: SupabaseClientProvider

    init(clientProvider: SupabaseClientProvider) {
        self.clientProvider = clientProvider
    }

    func fetchPoliticians(filters: PoliticianFilters) async throws -> [Politician] {
        []
    }

    func fetchPoliticianDetail(id: UUID) async throws -> Politician {
        throw NSError(domain: "PoliticianService", code: 1)
    }

    func fetchActions(for politicianID: UUID) async throws -> [ActionRecord] {
        []
    }
}
