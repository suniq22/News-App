import Foundation

enum APIKeyProvider {
    static var newsDataAPIKey: String {
        guard let key = Bundle.main.object(forInfoDictionaryKey: "NewsDataAPIKey") as? String else {
            fatalError("NewsDataAPIKey is missing in Info.plist. Check your Config.xcconfig.")
        }
        return key
    }
}
