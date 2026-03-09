import SwiftUI

struct ExploreView: View {
    let posts: [RecentPost]

    @State private var currentIndex: Int = 0
    @State private var progress: CGFloat = 0.0
    @State private var timer: Timer?
    @Environment(\.dismiss) private var dismiss

    private let autoAdvanceInterval: Double = 5.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if posts.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.4))
                    Text("게시글이 없습니다")
                        .foregroundColor(.white.opacity(0.6))
                }
            } else {
                let post = posts[currentIndex]

                // Background
                if let urlStr = post.thumbnailUrl, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .ignoresSafeArea()
                            .blur(radius: 20)
                            .overlay(Color.black.opacity(0.5))
                    } placeholder: {
                        gradientBackground(for: currentIndex)
                    }
                } else {
                    gradientBackground(for: currentIndex)
                }

                // Content overlay
                VStack(spacing: 0) {
                    // Top bar
                    HStack {
                        Button {
                            stopTimer()
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(12)
                                .background(Color.white.opacity(0.2))
                                .clipShape(Circle())
                        }
                        Spacer()
                        Text("\(currentIndex + 1) / \(posts.count)")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)

                    Spacer()

                    // Post info
                    VStack(alignment: .leading, spacing: 12) {
                        if let blogTitle = post.blogTitle {
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color.white.opacity(0.3))
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Text(String(blogTitle.prefix(1)))
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                    )
                                Text(blogTitle)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                        }

                        Text(post.postTitle)
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)

                        HStack(spacing: 12) {
                            Text(post.timeAgo)
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.7))

                            Spacer()

                            if let url = URL(string: post.postUrl) {
                                Link(destination: url) {
                                    HStack(spacing: 6) {
                                        Text("읽기")
                                            .font(.system(size: 14, weight: .semibold))
                                        Image(systemName: "arrow.up.right")
                                            .font(.system(size: 12, weight: .semibold))
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.white.opacity(0.25))
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule().stroke(Color.white.opacity(0.4), lineWidth: 1)
                                    )
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: geo.size.width * progress)
                        }
                    }
                    .frame(height: 3)
                    .padding(.bottom, 44)
                }
            }
        }
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    if value.translation.width < -50 {
                        advance(by: 1)
                    } else if value.translation.width > 50 {
                        advance(by: -1)
                    }
                }
        )
        .onAppear {
            startTimer()
        }
        .onDisappear {
            stopTimer()
        }
    }

    private func gradientBackground(for index: Int) -> some View {
        let colorSets: [[Color]] = [
            [.blue.opacity(0.85), .purple.opacity(0.85)],
            [.orange.opacity(0.85), .red.opacity(0.85)],
            [Color(red: 0.1, green: 0.6, blue: 0.4).opacity(0.85), .blue.opacity(0.85)],
            [.purple.opacity(0.85), .pink.opacity(0.85)],
            [Color(red: 0.1, green: 0.3, blue: 0.7).opacity(0.85), .cyan.opacity(0.85)],
        ]
        let c = colorSets[index % colorSets.count]
        return LinearGradient(colors: c, startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()
    }

    private func startTimer() {
        progress = 0
        timer?.invalidate()
        let interval = 0.05
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            DispatchQueue.main.async {
                progress += CGFloat(interval / autoAdvanceInterval)
                if progress >= 1.0 {
                    advance(by: 1)
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func advance(by delta: Int) {
        guard !posts.isEmpty else { return }
        withAnimation(.easeInOut(duration: 0.25)) {
            currentIndex = (currentIndex + delta + posts.count) % posts.count
        }
        startTimer()
    }
}
