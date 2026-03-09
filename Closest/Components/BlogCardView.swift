import SwiftUI

struct BlogCardView: View {
    let blog: DiscoverBlog

    private var platformColor: Color {
        switch blog.platform.lowercased() {
        case "tistory": return .orange
        case "velog": return .green
        case "naver": return Color(red: 0.03, green: 0.72, blue: 0.37)
        case "medium": return .black
        case "github.io", "github": return .purple
        case "wordpress": return Color(red: 0.0, green: 0.39, blue: 0.64)
        case "substack": return Color(red: 1.0, green: 0.47, blue: 0.18)
        case "hashnode": return Color(red: 0.15, green: 0.47, blue: 0.96)
        default: return .blue
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Thumbnail or gradient header
            ZStack(alignment: .topTrailing) {
                if let urlStr = blog.thumbnailUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        gradientBackground
                    }
                    .frame(height: 100)
                    .clipped()
                } else {
                    gradientBackground
                        .frame(height: 100)
                }

                // Platform badge
                Text(blog.platform.capitalized)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(platformColor)
                    .clipShape(Capsule())
                    .padding(8)
            }

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(blog.blogTitle)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                if let author = blog.author {
                    Text(author)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", blog.score))
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 2) {
                        Image(systemName: "doc.text")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                        Text("\(blog.postCount)개")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }

                if !blog.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(blog.tags.prefix(3), id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.system(size: 10))
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.blue.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
            .padding(12)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
    }

    private var gradientBackground: some View {
        LinearGradient(
            colors: [Color.blue.opacity(0.4), Color.purple.opacity(0.4)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
