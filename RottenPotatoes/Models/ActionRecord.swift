import Foundation

struct ActionRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let politicianID: UUID
    let type: ActionType
    let title: String
    let summary: String
    let vote: VoteChoice?
    let actionDate: Date
    let ideologicalScore: Double?
    let impactScore: Double
    let sourceURL: URL?
    let sourcePublisher: String?
}
