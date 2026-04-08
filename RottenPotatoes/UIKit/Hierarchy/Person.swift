import UIKit

struct Person: Hashable {
    let id: UUID
    let name: String
    let party: String
    let state: String
    let modelScore: Float
    let publicScore: Float
    let summary: String?
    let avatar: UIImage?

    init(
        id: UUID = UUID(),
        name: String,
        party: String,
        state: String,
        modelScore: Float,
        publicScore: Float,
        summary: String? = nil,
        avatar: UIImage? = nil
    ) {
        self.id = id
        self.name = name
        self.party = party
        self.state = state
        self.modelScore = modelScore
        self.publicScore = publicScore
        self.summary = summary
        self.avatar = avatar
    }
}
