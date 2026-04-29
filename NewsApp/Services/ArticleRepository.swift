import Combine

protocol ArticleRepositoryProtocol {
    var allArticlesStatePublisher: AnyPublisher<ViewState<[Article]>, Never> { get }
    var favoritesPublisher: AnyPublisher<[Article], Never> { get }
    var blockedPublisher: AnyPublisher<[Article], Never> { get }

    func loadInitial() async throws
    func refresh() async throws
    func loadNextPage() async

    func addToFavorites(_ article: Article) async throws
    func removeFromFavorites(_ article: Article) async throws
    func block(_ article: Article) async throws
    func unblock(_ article: Article) async throws
}

final class ArticleRepository: ArticleRepositoryProtocol {
    private let apiService: NewsAPIServiceProtocol
    private let storageService: ArticleStorageServiceProtocol

    private let apiArticlesSubject = CurrentValueSubject<[Article]?, Never>(nil)
    private let allStateSubject = CurrentValueSubject<ViewState<[Article]>, Never>(.idle)

    private var nextPageToken: String?
    private var isLoadingPage = false

    private var cancellables = Set<AnyCancellable>()

    var allArticlesStatePublisher: AnyPublisher<ViewState<[Article]>, Never> {
        allStateSubject.eraseToAnyPublisher()
    }

    var favoritesPublisher: AnyPublisher<[Article], Never> {
        storageService.favoritesPublisher
    }

    var blockedPublisher: AnyPublisher<[Article], Never> {
        storageService.blockedPublisher
    }

    init(
        apiService: NewsAPIServiceProtocol = NewsAPIService(),
        storageService: ArticleStorageServiceProtocol = ArticleStorageService()
    ) {
        self.apiService = apiService
        self.storageService = storageService
        setupBindings()
    }

    func loadInitial() async throws {
        allStateSubject.send(.loading)
        do {
            let result = try await apiService.fetchLatestNews(page: nil)
            nextPageToken = result.nextPage
            apiArticlesSubject.send(result.articles)
        } catch {
            allStateSubject.send(.error(error))
            throw error
        }
    }


    func refresh() async throws {
        nextPageToken = nil

        if apiArticlesSubject.value == nil {
            allStateSubject.send(.loading)
        }

        do {
            let result = try await apiService.fetchLatestNews(page: nil)
            nextPageToken = result.nextPage
            apiArticlesSubject.send(result.articles)
        } catch {
            if apiArticlesSubject.value == nil {
                allStateSubject.send(.error(error))
            }
            throw error
        }
    }

    func loadNextPage() async {
        guard !isLoadingPage else { return }
        guard let nextPageToken else { return }

        isLoadingPage = true
        defer { isLoadingPage = false }

        do {
            let result = try await apiService.fetchLatestNews(page: nextPageToken)
            self.nextPageToken = result.nextPage
            let current = apiArticlesSubject.value ?? []
            apiArticlesSubject.send(current + result.articles)
        } catch {
            print("loadNextPage error: \(error)")
        }
    }

    func addToFavorites(_ article: Article) async throws {
        try await storageService.addToFavorites(article)
    }

    func removeFromFavorites(_ article: Article) async throws {
        try await storageService.removeFromFavorites(article)
    }

    func block(_ article: Article) async throws {
        try await storageService.block(article)
    }

    func unblock(_ article: Article) async throws {
        try await storageService.unblock(article)
    }

    private func setupBindings() {
        Publishers.CombineLatest(
            apiArticlesSubject,
            storageService.hiddenIDsPublisher
        )
        .compactMap { apiArticles, hiddenIDs -> ViewState<[Article]>? in
            guard let apiArticles else { return nil }
            let filtered = apiArticles.filter { !hiddenIDs.contains($0.id) }
            if filtered.isEmpty {
                return .empty
            }
            return .loaded(filtered)
        }
        .sink { [weak self] state in
            self?.allStateSubject.send(state)
        }
        .store(in: &cancellables)
    }
}
