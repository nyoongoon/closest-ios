import Foundation
import SwiftUI

@MainActor
final class DiscoverViewModel: ObservableObject {
    @Published var categories: [DiscoverCategory] = []
    @Published var blogs: [DiscoverBlog] = []
    @Published var selectedCategory: DiscoverCategory?
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var hasMore: Bool = true
    @Published var errorMessage: String?

    private var currentPage: Int = 0
    private let pageSize = 20
    private let apiService = APIService.shared

    var filteredBlogs: [DiscoverBlog] {
        if searchText.isEmpty {
            return blogs
        }
        return blogs.filter {
            $0.blogTitle.localizedCaseInsensitiveContains(searchText) ||
            ($0.author ?? "").localizedCaseInsensitiveContains(searchText) ||
            $0.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
        }
    }

    func loadInitial() async {
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.fetchCategories() }
            group.addTask { await self.fetchBlogs(reset: true) }
        }
    }

    func fetchCategories() async {
        do {
            categories = try await apiService.fetchDiscoverCategories()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func selectCategory(_ category: DiscoverCategory?) async {
        selectedCategory = category
        await fetchBlogs(reset: true)
    }

    func fetchBlogs(reset: Bool = false) async {
        guard !isLoading else { return }

        if reset {
            currentPage = 0
            hasMore = true
            blogs = []
        }

        guard hasMore else { return }

        isLoading = reset
        isLoadingMore = !reset
        errorMessage = nil
        defer {
            isLoading = false
            isLoadingMore = false
        }

        do {
            let response = try await apiService.fetchDiscoverBlogs(
                category: selectedCategory?.slug,
                page: currentPage,
                size: pageSize
            )
            if reset {
                blogs = response.blogs
            } else {
                blogs.append(contentsOf: response.blogs)
            }
            hasMore = response.hasMore
            currentPage += 1
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func loadMoreIfNeeded(currentItem: DiscoverBlog) async {
        guard let last = filteredBlogs.last, last.id == currentItem.id, !isLoadingMore else { return }
        await fetchBlogs(reset: false)
    }
}
