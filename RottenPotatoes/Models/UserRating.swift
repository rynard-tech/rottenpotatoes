import Foundation

struct UserRating: Identifiable, Codable, Hashable {
    let id: UUID
    let userID: UUID
    let politicianID: UUID
    let score: Double
}
