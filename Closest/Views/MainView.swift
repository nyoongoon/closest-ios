import SwiftUI

// MARK: - Animated Node State
struct AnimatedNode: Identifiable {
    let id: Int64
    let title: String
    let thumbnailUrl: String?
    let newPostsCnt: Int
    let blogUrl: String
    var angle: Double       // current angle around center
    var radius: CGFloat     // orbit radius
    var speed: Double       // angular speed (rad/s)
    var floatPhase: Double  // phase for sin wave offset
    var floatAmplitude: CGFloat
    var nodeRadius: CGFloat
}

// MARK: - MainView
struct MainView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = MainViewModel()
    @State private var nodes: [AnimatedNode] = []
    @State private var selectedNode: AnimatedNode?
    @State private var showLogin: Bool = false
    @State private var showExplore: Bool = false
    @State private var showFeed: Bool = false
    @State private var animationPhase: Double = 0

    // Timer-based animation
    let animTimer = Timer.publish(every: 0.033, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color.blue.opacity(0.04)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // ---- Canvas Half ----
                    canvasSection(geo: geo)
                        .frame(height: geo.size.height * 0.55)

                    // ---- Feed Half ----
                    feedSection(geo: geo)
                        .frame(height: geo.size.height * 0.45)
                }
            }
        }
        .onReceive(animTimer) { _ in
            animationPhase += 0.033
            updateNodePositions()
        }
        .task {
            await viewModel.loadAll(isLoggedIn: authViewModel.isLoggedIn)
            buildNodes(screenSize: UIScreen.main.bounds.size)
        }
        .onChange(of: viewModel.subscriptions) { _ in
            buildNodes(screenSize: UIScreen.main.bounds.size)
        }
        .sheet(isPresented: $showLogin) {
            LoginView().environmentObject(authViewModel)
        }
        .fullScreenCover(isPresented: $showExplore) {
            ExploreViewWrapper()
        }
        .gesture(
            DragGesture(minimumDistance: 40)
                .onEnded { value in
                    if value.translation.width < -60 {
                        showExplore = true
                    }
                }
        )
    }

    // MARK: - Canvas Section

    @ViewBuilder
    private func canvasSection(geo: GeometryProxy) -> some View {
        ZStack {
            // Node circles
            ForEach(nodes) { node in
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height * 0.55 / 2)
                let x = center.x + cos(node.angle) * node.radius + sin(animationPhase * node.speed + node.floatPhase) * node.floatAmplitude
                let y = center.y + sin(node.angle) * node.radius + cos(animationPhase * node.speed * 0.7 + node.floatPhase) * node.floatAmplitude

                BlogNodeCircle(
                    node: node,
                    isCenter: false
                )
                .frame(width: node.nodeRadius * 2, height: node.nodeRadius * 2)
                .position(x: x, y: y)
                .onTapGesture {
                    withAnimation(.spring()) {
                        selectedNode = node
                    }
                }
            }

            // Center circle
            let centerNode = AnimatedNode(
                id: 0,
                title: authViewModel.isLoggedIn ? "나" : "Guest",
                thumbnailUrl: nil,
                newPostsCnt: 0,
                blogUrl: "",
                angle: 0,
                radius: 0,
                speed: 0,
                floatPhase: 0,
                floatAmplitude: 0,
                nodeRadius: 38
            )
            BlogNodeCircle(node: centerNode, isCenter: true, isLoggedIn: authViewModel.isLoggedIn)
                .frame(width: 76, height: 76)
                .position(x: geo.size.width / 2, y: geo.size.height * 0.55 / 2)
                .onTapGesture {
                    if !authViewModel.isLoggedIn {
                        showLogin = true
                    }
                }

            // Loading indicator
            if viewModel.isLoadingSubscriptions {
                VStack {
                    Spacer()
                    HStack {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("불러오는 중...")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(8)
                    .background(Color(.systemBackground).opacity(0.9))
                    .clipShape(Capsule())
                    .padding(.bottom, 12)
                }
            }

            // Top-right account button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        if authViewModel.isLoggedIn {
                            authViewModel.logout()
                        } else {
                            showLogin = true
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: authViewModel.isLoggedIn ? "person.fill.checkmark" : "person.badge.plus")
                                .font(.system(size: 14))
                            Text(authViewModel.isLoggedIn ? "로그아웃" : "로그인")
                                .font(.system(size: 13, weight: .medium))
                        }
                        .foregroundColor(authViewModel.isLoggedIn ? .secondary : .blue)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color(.systemBackground).opacity(0.95))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                    }
                    .padding(.top, 12)
                    .padding(.trailing, 16)
                }
                Spacer()
            }

            // Swipe hint
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button {
                        showExplore = true
                    } label: {
                        HStack(spacing: 6) {
                            Text("숏츠 탐색")
                                .font(.system(size: 12, weight: .medium))
                            Image(systemName: "play.fill")
                                .font(.system(size: 12))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.85))
                        .clipShape(Capsule())
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 12)
                }
            }
        }
        .overlay(
            // Node popover
            Group {
                if let node = selectedNode {
                    NodePopover(node: node) {
                        selectedNode = nil
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
        )
        .clipped()
    }

    // MARK: - Feed Section

    @ViewBuilder
    private func feedSection(geo: GeometryProxy) -> some View {
        VStack(spacing: 0) {
            // Feed header
            HStack {
                Text("최근 게시글")
                    .font(.system(size: 16, weight: .semibold))
                Spacer()
                if viewModel.totalPages > 1 {
                    HStack(spacing: 8) {
                        Button {
                            withAnimation { viewModel.prevPage() }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(viewModel.currentPage > 0 ? .blue : .secondary)
                        }
                        .disabled(viewModel.currentPage == 0)

                        Text("\(viewModel.currentPage + 1)/\(viewModel.totalPages)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)

                        Button {
                            withAnimation { viewModel.nextPage() }
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(viewModel.currentPage < viewModel.totalPages - 1 ? .blue : .secondary)
                        }
                        .disabled(viewModel.currentPage >= viewModel.totalPages - 1)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Divider()

            if viewModel.isLoadingPosts {
                VStack {
                    Spacer()
                    ProgressView("게시글 불러오는 중...")
                    Spacer()
                }
            } else if viewModel.currentPagePosts.isEmpty {
                VStack {
                    Spacer()
                    Text("게시글이 없습니다")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.currentPagePosts) { post in
                            Link(destination: URL(string: post.postUrl) ?? URL(string: "https://example.com")!) {
                                PostCardView(post: post)
                                    .foregroundColor(.primary)
                            }
                            Divider()
                                .padding(.leading, 88)
                        }
                    }
                }
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.07), radius: 12, x: 0, y: -4)
    }

    // MARK: - Node Building

    private func buildNodes(screenSize: CGSize) {
        let sources: [(id: Int64, title: String, thumb: String?, newCnt: Int, url: String)]

        if authViewModel.isLoggedIn && !viewModel.subscriptions.isEmpty {
            sources = viewModel.subscriptions.map {
                (
                    id: $0.subscriptionId,
                    title: $0.nickName ?? $0.uri,
                    thumb: $0.thumbnailUrl,
                    newCnt: $0.newPostsCnt,
                    url: $0.uri
                )
            }
        } else {
            // Guest: use feed posts as proxy nodes
            sources = viewModel.feedPosts.prefix(12).enumerated().map { (i, post) in
                (
                    id: Int64(i + 1),
                    title: post.blogTitle ?? "Blog \(i+1)",
                    thumb: post.thumbnailUrl,
                    newCnt: 0,
                    url: post.blogUrl ?? ""
                )
            }
        }

        let count = sources.count
        guard count > 0 else { return }

        let minR: CGFloat = 80
        let maxR: CGFloat = min(screenSize.width, screenSize.height * 0.55) * 0.45

        nodes = sources.enumerated().map { (i, source) in
            let baseAngle = (Double(i) / Double(count)) * 2 * .pi
            let orbitR = count <= 5
                ? CGFloat.random(in: minR...maxR * 0.7)
                : CGFloat.random(in: minR...maxR)

            return AnimatedNode(
                id: source.id,
                title: source.title,
                thumbnailUrl: source.thumb,
                newPostsCnt: source.newCnt,
                blogUrl: source.url,
                angle: baseAngle,
                radius: orbitR,
                speed: Double.random(in: 0.08...0.25) * (Bool.random() ? 1 : -1),
                floatPhase: Double.random(in: 0...(2 * .pi)),
                floatAmplitude: CGFloat.random(in: 4...14),
                nodeRadius: CGFloat.random(in: 22...34)
            )
        }
    }

    private func updateNodePositions() {
        // Gentle angle drift for orbiting feel (very slow)
        for i in nodes.indices {
            nodes[i].angle += nodes[i].speed * 0.033 * 0.15
        }
    }
}

// MARK: - Blog Node Circle (simplified, no tap logic — tap handled in parent)
struct BlogNodeCircle: View {
    let node: AnimatedNode
    var isCenter: Bool = false
    var isLoggedIn: Bool = false

    var body: some View {
        ZStack {
            Circle()
                .fill(isCenter
                    ? (isLoggedIn ? Color.blue : Color(.systemGray3))
                    : Color.white)
                .overlay(
                    Circle().stroke(
                        isCenter
                            ? Color.clear
                            : Color.blue.opacity(0.3),
                        lineWidth: 2
                    )
                )
                .shadow(color: Color.black.opacity(isCenter ? 0.2 : 0.1), radius: isCenter ? 10 : 6, x: 0, y: 3)

            if isCenter {
                Image(systemName: isLoggedIn ? "person.fill" : "person")
                    .font(.system(size: node.nodeRadius * 0.75))
                    .foregroundColor(.white)
            } else if let urlStr = node.thumbnailUrl, let url = URL(string: urlStr) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Text(String(node.title.prefix(1)))
                        .font(.system(size: node.nodeRadius * 0.65, weight: .bold))
                        .foregroundColor(.blue)
                }
                .clipShape(Circle())
                .frame(width: node.nodeRadius * 2 - 4, height: node.nodeRadius * 2 - 4)
            } else {
                Text(String(node.title.prefix(1)))
                    .font(.system(size: node.nodeRadius * 0.65, weight: .bold))
                    .foregroundColor(.blue)
            }

            // New posts badge
            if !isCenter && node.newPostsCnt > 0 {
                VStack {
                    HStack {
                        Spacer()
                        Text("\(node.newPostsCnt)")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.white)
                            .padding(3)
                            .background(Color.red)
                            .clipShape(Circle())
                            .offset(x: 4, y: -4)
                    }
                    Spacer()
                }
                .frame(width: node.nodeRadius * 2, height: node.nodeRadius * 2)
            }
        }
    }
}

// MARK: - Node Popover
struct NodePopover: View {
    let node: AnimatedNode
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            HStack {
                Spacer()
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Circle()
                            .fill(Color.blue.opacity(0.15))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Text(String(node.title.prefix(1)))
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.blue)
                            )
                        VStack(alignment: .leading, spacing: 2) {
                            Text(node.title)
                                .font(.system(size: 15, weight: .semibold))
                                .lineLimit(1)
                            if node.newPostsCnt > 0 {
                                Text("새 글 \(node.newPostsCnt)개")
                                    .font(.system(size: 12))
                                    .foregroundColor(.blue)
                            }
                        }
                        Spacer()
                        Button(action: onDismiss) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13))
                                .foregroundColor(.secondary)
                        }
                    }

                    if let url = URL(string: node.blogUrl), !node.blogUrl.isEmpty {
                        Link(destination: url) {
                            HStack {
                                Spacer()
                                Text("블로그 방문")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding(.vertical, 10)
                            .background(Color.blue)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                .padding(16)
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 8)
                .padding(.horizontal, 24)
                Spacer()
            }
            .padding(.bottom, 80)
        }
        .background(Color.black.opacity(0.001)) // Hit area
        .onTapGesture { onDismiss() }
    }
}
