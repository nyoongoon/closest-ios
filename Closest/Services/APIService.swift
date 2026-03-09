import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse(Int)
    case decodingError(Error)
    case networkError(Error)
    case unauthorized

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse(let code): return "Server error: \(code)"
        case .decodingError(let e): return "Decoding error: \(e.localizedDescription)"
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .unauthorized: return "Unauthorized. Please log in again."
        }
    }
}

@MainActor
final class APIService: ObservableObject {
    static let shared = APIService()

    private let session: URLSession
    private let baseURL: String

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
        self.baseURL = Config.apiBaseURL
    }

    // MARK: - Generic Request

    private func request<T: Decodable>(
        _ path: String,
        method: String = "GET",
        body: Data? = nil,
        requiresAuth: Bool = false
    ) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidURL
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        if requiresAuth, let token = AuthService.shared.accessToken {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = body {
            req.httpBody = body
        }

        let (data, response) = try await session.data(for: req)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse(0)
        }

        if httpResponse.statusCode == 401 {
            throw APIError.unauthorized
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse(httpResponse.statusCode)
        }

        let decoder = JSONDecoder()
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Subscriptions

    func fetchSubscriptions() async throws -> [SubscriptionResponse] {
        try await request("/subscriptions/blogs/close?lang=\(Config.lang)", requiresAuth: true)
    }

    // MARK: - Posts

    func fetchRecentPosts(limit: Int = 100) async throws -> [RecentPost] {
        try await request("/posts/recent?limit=\(limit)&lang=\(Config.lang)")
    }

    func fetchFeedPosts(limit: Int = 100) async throws -> [RecentPost] {
        try await request("/posts/feed?limit=\(limit)&lang=\(Config.lang)")
    }

    // MARK: - Auth

    func signIn(email: String, password: String) async throws -> AuthResponse {
        let body = try JSONEncoder().encode(SignInRequest(email: email, password: password))
        return try await request("/member/auth/signin", method: "POST", body: body)
    }

    func signUp(email: String, password: String, confirmPassword: String) async throws {
        struct EmptyResponse: Decodable {}
        let body = try JSONEncoder().encode(SignUpRequest(email: email, password: password, confirmPassword: confirmPassword))
        let _: EmptyResponse = try await request("/member/auth/signup", method: "POST", body: body)
    }

    // MARK: - Discover

    func fetchDiscoverCategories() async throws -> [DiscoverCategory] {
        try await request("/discover/categories")
    }

    func fetchDiscoverBlogs(category: String? = nil, page: Int = 0, size: Int = 20) async throws -> DiscoverBlogsResponse {
        var path = "/discover/blogs?page=\(page)&size=\(size)"
        if let category = category, !category.isEmpty {
            path += "&category=\(category.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? category)"
        }
        return try await request(path)
    }

    func fetchDiscoverTags(limit: Int = 30) async throws -> [DiscoverTag] {
        try await request("/discover/tags?limit=\(limit)")
    }
}
