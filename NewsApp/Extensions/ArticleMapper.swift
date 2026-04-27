import Foundation
extension ArticleDTO {
    func toDomain() -> Article? {
        guard
            let articleId, !articleId.isEmpty,
            let title, !title.isEmpty,
            let linkString = link,
            let articleURL = URL(string: linkString),
            let pubDateString = pubDate,
            let date = DateFormatters.apiPubDate.date(from: pubDateString),
            let categoryArray = category,
            let firstCategory = categoryArray.first,
            let sourceName
        else {
            return nil
        }

        let sourceIconURL = sourceIcon.flatMap(URL.init(string:))

        return Article(
            id: articleId,
            title: title,
            category: firstCategory,
            publishedAt: date,
            articleURL: articleURL,
            sourceIconURL: sourceIconURL,
            sourceName: sourceName
            )
    }

}
