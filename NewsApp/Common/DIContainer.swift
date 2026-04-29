final class DIContainer {
    static let shared = DIContainer()

    lazy var articleRepository: ArticleRepositoryProtocol = ArticleRepository()
    lazy var feedBuilder: FeedBuilderProtocol = FeedBuilder()
    lazy var newsViewModel: NewsViewModel = NewsViewModel(
        articleRepository: articleRepository,
        feedBuilder: feedBuilder
    )
}
