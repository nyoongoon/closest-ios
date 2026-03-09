import SwiftUI

struct DiscoverView: View {
    @StateObject private var viewModel = DiscoverViewModel()
    @State private var showExplore: Bool = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        TextField("블로그 검색", text: $viewModel.searchText)
                            .autocapitalization(.none)
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal, 16)

                    // Category chips
                    if !viewModel.categories.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                CategoryChip(
                                    title: "전체",
                                    isSelected: viewModel.selectedCategory == nil
                                ) {
                                    Task { await viewModel.selectCategory(nil) }
                                }

                                ForEach(viewModel.categories) { category in
                                    CategoryChip(
                                        title: "\(category.icon) \(category.name)",
                                        isSelected: viewModel.selectedCategory?.id == category.id
                                    ) {
                                        Task { await viewModel.selectCategory(category) }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }

                    // Blog grid
                    if viewModel.isLoading && viewModel.blogs.isEmpty {
                        VStack {
                            ProgressView("블로그 불러오는 중...")
                                .frame(maxWidth: .infinity)
                                .padding(.top, 60)
                        }
                    } else if viewModel.filteredBlogs.isEmpty && !viewModel.isLoading {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)
                            Text("블로그를 찾을 수 없습니다")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.filteredBlogs) { blog in
                                Link(destination: URL(string: blog.blogUrl) ?? URL(string: "https://example.com")!) {
                                    BlogCardView(blog: blog)
                                }
                                .onAppear {
                                    Task { await viewModel.loadMoreIfNeeded(currentItem: blog) }
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        if viewModel.isLoadingMore {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.system(size: 13))
                            .foregroundColor(.red)
                            .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 20)
            }
            .navigationTitle("탐색")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showExplore = true
                    } label: {
                        Image(systemName: "play.rectangle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .task {
                await viewModel.loadInitial()
            }
            .refreshable {
                await viewModel.fetchBlogs(reset: true)
            }
            .fullScreenCover(isPresented: $showExplore) {
                ExploreViewWrapper()
            }
        }
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray5))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// Wrapper to load feed posts for ExploreView
struct ExploreViewWrapper: View {
    @State private var posts: [RecentPost] = []
    @State private var isLoading = true

    var body: some View {
        Group {
            if isLoading {
                ZStack {
                    Color.black.ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                }
            } else {
                ExploreView(posts: posts)
            }
        }
        .task {
            do {
                posts = try await APIService.shared.fetchFeedPosts()
            } catch {}
            isLoading = false
        }
    }
}
