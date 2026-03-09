import Foundation
import SwiftUI

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let authService = AuthService.shared
    private let apiService = APIService.shared

    init() {
        self.isLoggedIn = authService.isLoggedIn
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await apiService.signIn(email: email, password: password)
            authService.saveTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(email: String, password: String, confirmPassword: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            try await apiService.signUp(email: email, password: password, confirmPassword: confirmPassword)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func logout() {
        authService.logout()
        isLoggedIn = false
    }
}
