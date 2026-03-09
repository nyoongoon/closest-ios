import Foundation

struct SignInRequest: Codable {
    let email: String
    let password: String
}

struct SignUpRequest: Codable {
    let email: String
    let password: String
    let confirmPassword: String
}

struct AuthResponse: Codable {
    let accessToken: String
    let refreshToken: String
}
