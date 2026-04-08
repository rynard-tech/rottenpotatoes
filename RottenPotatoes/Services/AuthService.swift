import Foundation

final class AuthService {
    private let clientProvider: SupabaseClientProvider

    init(clientProvider: SupabaseClientProvider) {
        self.clientProvider = clientProvider
    }

    func currentUserID() async throws -> UUID? {
        nil
    }
}
