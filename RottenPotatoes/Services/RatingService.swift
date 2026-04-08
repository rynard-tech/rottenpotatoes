import Foundation

struct RatingAggregate: Codable {
    let politicianID: UUID
    let userScoreAverage: Double
    let userScoreCount: Int
}

final class RatingService {
    private let clientProvider: SupabaseClientProvider

    init(clientProvider: SupabaseClientProvider) {
        self.clientProvider = clientProvider
    }

    func submitRating(politicianID: UUID, score: Double) async throws -> RatingAggregate {
        // Call Supabase RPC: submit_user_rating
        RatingAggregate(politicianID: politicianID, userScoreAverage: score, userScoreCount: 1)
    }

    func deleteRating(politicianID: UUID) async throws -> RatingAggregate {
        // Call Supabase RPC: delete_user_rating
        RatingAggregate(politicianID: politicianID, userScoreAverage: 0, userScoreCount: 0)
    }
}
