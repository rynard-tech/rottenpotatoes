import Foundation

struct NewsItem: Identifiable, Codable, Hashable {
    let id: UUID
    let headline: String
    let publisher: String
    let url: URL
    let publishedAt: Date
    let summary: String?
}
