import Foundation

struct SubscriptionResponse: Codable, Identifiable {
    let subscriptionId: Int64
    let uri: String
    let thumbnailUrl: String?
    let nickName: String?
    let newPostsCnt: Int
    let visitCnt: Int64
    let publishedDateTime: String?

    var id: Int64 { subscriptionId }
}
