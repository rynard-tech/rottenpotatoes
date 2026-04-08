import Foundation

struct PoliticianFilters: Hashable {
    var chamber: Chamber?
    var state: String?
    var sort: PoliticianSort = .name
}

enum PoliticianSort: String, CaseIterable {
    case name
    case expertScore
    case crowdScore
}
