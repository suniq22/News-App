import Foundation

enum NewsEndpoint: APIEndpoint {
    case latest(page: String?)

    var baseURL: URL {
        URL(string: "https://newsdata.io/api/1")!
    }

    var path: String {
        switch self {
        case .latest:
            return "/latest"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .latest(let page):
            var items: [URLQueryItem] = [
                URLQueryItem(name: "apiKey", value: APIKeyProvider.newsDataAPIKey),
                URLQueryItem(name: "language", value: LanguageProvider.current)
            ]
            if let page {
                items.append(URLQueryItem(name: "page", value: page))
            }
            return items
        }
    }
}
