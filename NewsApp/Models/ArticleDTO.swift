import Foundation

struct ArticleDTO: Decodable {
    let articleId: String?
    let title: String?
    let link: String?
    let pubDate: String?
    let category: [String]?
    let sourceIcon: String?
    let sourceName: String?

    enum CodingKeys: String, CodingKey {
        case articleId = "article_id"
        case title
        case link
        case pubDate
        case category
        case sourceIcon = "source_icon"
        case sourceName = "source_name"
    }
}
