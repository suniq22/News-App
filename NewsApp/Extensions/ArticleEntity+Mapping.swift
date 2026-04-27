import Foundation
import CoreData

extension ArticleEntity {
    func toArticle() -> Article? {
        guard let id,
              let title,
              let category,
              let articleURLString = articleURL,
              let articleURL = URL(string: articleURLString),
              let publishedAt,
              let sourceName
        else { return nil }

        let sourceIconURL = sourceIconURL.flatMap { URL(string: $0) }

        return Article(
            id: id,
            title: title,
            category: category,
            publishedAt: publishedAt,
            articleURL: articleURL,
            sourceIconURL: sourceIconURL,
            sourceName: sourceName
        )
    }

    func update(from article: Article, status: ArticleStatus) {
        self.id = article.id
        self.title = article.title
        self.category = article.category
        self.publishedAt = article.publishedAt
        self.articleURL = article.articleURL.absoluteString
        self.sourceIconURL = article.sourceIconURL?.absoluteString
        self.sourceName = article.sourceName
        self.status = status.rawValue
    }

    static func from(article: Article, status: ArticleStatus, context: NSManagedObjectContext) -> ArticleEntity {
        let articleEntity = ArticleEntity(context: context)
        articleEntity.update(from: article, status: status)
        return articleEntity
    }
}
