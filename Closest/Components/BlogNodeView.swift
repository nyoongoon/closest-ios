import SwiftUI

struct BlogNode: Identifiable {
    let id: Int64
    let title: String
    let thumbnailUrl: String?
    let newPostsCnt: Int
    var position: CGPoint
    var velocity: CGPoint
    var targetOffset: CGPoint
    let radius: CGFloat
}

struct BlogNodeView: View {
    let node: BlogNode
    let isCenter: Bool
    let isLoggedIn: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(isCenter ? (isLoggedIn ? Color.blue : Color.gray) : Color.white)
                    .overlay(
                        Circle()
                            .stroke(
                                isCenter
                                    ? (isLoggedIn ? Color.blue.opacity(0.3) : Color.gray.opacity(0.3))
                                    : Color.blue.opacity(0.4),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)

                if !isCenter, let urlStr = node.thumbnailUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .clipShape(Circle())
                    .frame(width: node.radius * 2 - 4, height: node.radius * 2 - 4)
                } else if isCenter {
                    Image(systemName: isLoggedIn ? "person.fill" : "person")
                        .font(.system(size: node.radius * 0.8))
                        .foregroundColor(.white)
                } else {
                    Text(String(node.title.prefix(1)))
                        .font(.system(size: node.radius * 0.7, weight: .bold))
                        .foregroundColor(.blue)
                }

                if !isCenter && node.newPostsCnt > 0 {
                    VStack {
                        HStack {
                            Spacer()
                            Text("\(node.newPostsCnt)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(4)
                                .background(Color.red)
                                .clipShape(Circle())
                                .offset(x: 4, y: -4)
                        }
                        Spacer()
                    }
                    .frame(width: node.radius * 2, height: node.radius * 2)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(width: node.radius * 2, height: node.radius * 2)
    }
}
