import Foundation

struct Politician: Identifiable, Codable, Hashable {
    let id: UUID
    let slug: String
    let name: String
    let role: String
    let state: String?
    let bioguideID: String?
    let voteviewICPSR: Int?
    let party: Party
    let bio: String?
    let photoURL: URL?
    let sourceProfileURL: URL?
    let officialWebsiteURL: URL?
    let chamber: Chamber
    let current: Bool
    let expertScore: Double?
    let expertScoreSource: String?
    let expertScoreConfidence: Double?
    let lastScoreUpdatedAt: Date?
    let userScoreAverage: Double
    let userScoreCount: Int
}

enum Party: String, Codable, CaseIterable {
    case democrat
    case republican
    case independent
    case other
}

enum Chamber: String, Codable, CaseIterable {
    case house
    case senate
    case executive
    case other
}

enum ActionType: String, Codable, CaseIterable {
    case billVote = "bill_vote"
    case executiveOrder = "executive_order"
    case statement
    case policyAction = "policy_action"
    case appointment
    case proceduralVote = "procedural_vote"
    case other
}

enum VoteChoice: String, Codable, CaseIterable {
    case yes
    case no
    case abstain
    case signed
    case vetoed
    case issued
    case supported
    case opposed
    case other
}
