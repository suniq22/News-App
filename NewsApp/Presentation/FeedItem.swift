enum FeedItem: Identifiable {
    case article(Article)
    case ad(AdKind)

    var id: String {
        switch self {
        case .article(let a): return "article_\(a.id)"
        case .ad(let kind):   return "ad_\(kind)"
        }
    }
}
