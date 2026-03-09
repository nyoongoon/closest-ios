import Foundation
import SwiftUI

@MainActor
final class MainViewModel: ObservableObject {
    @Published var subscriptions: [SubscriptionResponse] = []
    @Published var recentPosts: [RecentPost] = []
    @Published var feedPosts: [RecentPost] = []
    @Published var isLoadingSubscriptions: Bool = false
    @Published var isLoadingPosts: Bool = false
    @Published var errorMessage: String?
    @Published var currentPage: Int = 0

    private let pageSize = 10
    private let apiService = APIService.shared

    var currentPagePosts: [RecentPost] {
        let start = currentPage * pageSize
        let end = min(start + pageSize, feedPosts.count)
        guard start < feedPosts.count else { return [] }
        return Array(feedPosts[start..<end])
    }

    var totalPages: Int {
        max(1, Int(ceil(Double(feedPosts.count) / Double(pageSize))))
    }

    func loadAll(isLoggedIn: Bool) async {
        await withTaskGroup(of: Void.self) { group in
            if isLoggedIn {
                group.addTask { await self.fetchSubscriptions() }
            }
            group.addTask { await self.fetchFeedPosts() }
        }
    }

    func fetchSubscriptions() async {
        isLoadingSubscriptions = true
        errorMessage = nil
        defer { isLoadingSubscriptions = false }

        do {
            subscriptions = try await apiService.fetchSubscriptions()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func fetchRecentPosts() async {
        isLoadingPosts = true
        defer { isLoadingPosts = false }

        do {
            recentPosts = try await apiService.fetchRecentPosts()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func fetchFeedPosts() async {
        isLoadingPosts = true
        defer { isLoadingPosts = false }

        do {
            feedPosts = try await apiService.fetchFeedPosts()
            currentPage = 0
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func nextPage() {
        if currentPage < totalPages - 1 {
            currentPage += 1
        }
    }

    func prevPage() {
        if currentPage > 0 {
            currentPage -= 1
        }
    }
}
