import SwiftUI

struct PostCardView: View {
    let post: RecentPost

    var body: some View {
        HStack(spacing: 12) {
            if let urlStr = post.thumbnailUrl, let url = URL(string: urlStr) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "doc.text")
                            .foregroundColor(.blue.opacity(0.7))
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(post.postTitle)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                HStack(spacing: 6) {
                    if let blogTitle = post.blogTitle {
                        Text(blogTitle)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    if !post.timeAgo.isEmpty {
                        Text("·")
                            .foregroundColor(.secondary)
                            .font(.system(size: 12))
                        Text(post.timeAgo)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
