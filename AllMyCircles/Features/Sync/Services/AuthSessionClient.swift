import Foundation

@MainActor
final class AuthSessionClient: AccountSessionClient {
    var session: AccountSession

    init(session: AccountSession = AccountSession(status: .signedOut)) {
        self.session = session
    }
}
