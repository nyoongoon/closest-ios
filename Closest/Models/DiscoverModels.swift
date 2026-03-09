import Foundation

struct DiscoverCategory: Codable, Identifiable {
    let id: Int64
    let name: String
    let slug: String
    let icon: String
    let sortOrder: Int
    let blogCount: Int
}

struct DiscoverBlog: Codable, Identifiable {
    let blogId: Int64
    let rssUrl: String
    let blogUrl: String
    let blogTitle: String
    let author: String?
    let thumbnailUrl: String?
    let platform: String
    let score: Double
    let postCount: Int
    let tags: [String]
    let categories: [String]

    var id: Int64 { blogId }
}

struct DiscoverBlogsResponse: Codable {
    let blogs: [DiscoverBlog]
    let hasMore: Bool
    let page: Int
}

struct DiscoverTag: Codable, Identifiable {
    let id: Int64
    let name: String
    let slug: String
    let blogCount: Int
}
