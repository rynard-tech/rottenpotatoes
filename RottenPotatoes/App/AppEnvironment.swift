import Foundation
import Observation

@Observable
final class AppEnvironment {
    let authService: AuthService
    let politicianService: PoliticianService
    let ratingService: RatingService
    let newsService: NewsService

    init(
        authService: AuthService,
        politicianService: PoliticianService,
        ratingService: RatingService,
        newsService: NewsService
    ) {
        self.authService = authService
        self.politicianService = politicianService
        self.ratingService = ratingService
        self.newsService = newsService
    }

    static func bootstrap() -> AppEnvironment {
        let clientProvider = SupabaseClientProvider()
        let authService = AuthService(clientProvider: clientProvider)
        let politicianService = PoliticianService(clientProvider: clientProvider)
        let ratingService = RatingService(clientProvider: clientProvider)
        let newsService = NewsService(clientProvider: clientProvider)

        return AppEnvironment(
            authService: authService,
            politicianService: politicianService,
            ratingService: ratingService,
            newsService: newsService
        )
    }
}
