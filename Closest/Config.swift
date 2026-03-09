import Foundation

enum Config {
    static let apiBaseURL = "https://nest-supplemental-calculators-confidence.trycloudflare.com"

    static var lang: String {
        let code = Locale.current.language.languageCode?.identifier ?? "ko"
        switch code {
        case "ko": return "ko"
        case "en": return "en"
        case "ja": return "ja"
        case "zh": return "zh"
        default: return "ko"
        }
    }
}
