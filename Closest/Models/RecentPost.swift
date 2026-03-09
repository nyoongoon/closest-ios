import Foundation

struct RecentPost: Codable, Identifiable {
    let postTitle: String
    let postUrl: String
    let publishedDateTime: String?
    let blogTitle: String?
    let blogUrl: String?
    let thumbnailUrl: String?

    var id: String { postUrl }

    var timeAgo: String {
        guard let dateStr = publishedDateTime else { return "" }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: dateStr) {
            return date.timeAgoDisplay()
        }
        // Fallback without fractional seconds
        let formatter2 = ISO8601DateFormatter()
        if let date = formatter2.date(from: dateStr) {
            return date.timeAgoDisplay()
        }
        return dateStr
    }
}

private extension Date {
    func timeAgoDisplay() -> String {
        let seconds = Int(-timeIntervalSinceNow)
        if seconds < 60 { return "방금 전" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)분 전" }
        let hours = minutes / 60
        if hours < 24 { return "\(hours)시간 전" }
        let days = hours / 24
        if days < 30 { return "\(days)일 전" }
        let months = days / 30
        if months < 12 { return "\(months)개월 전" }
        return "\(months / 12)년 전"
    }
}
