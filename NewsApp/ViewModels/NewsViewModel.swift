import SwiftUI
import Combine

@Observable
final class NewsViewModel {
    var selectedSegment: NewsSegment = .all
    var allNewsState: ViewState<[FeedItem]> = .idle

    var favorites: [Article] = []
    var blocked: [Article] = []

    var alertState: NewsAlert? = nil

    var isManualRefreshing: Bool = false

    private let articleRepository: ArticleRepositoryProtocol
    private let feedBuilder: FeedBuilderProtocol
    private var adOrder: [AdKind] = []
    private var hasLoadedOnce: Bool = false
    private var cancellables: Set<AnyCancellable> = []

    init(
        articleRepository: ArticleRepositoryProtocol,
        feedBuilder: FeedBuilderProtocol
    ) {
        self.articleRepository = articleRepository
        self.feedBuilder = feedBuilder
        adOrder = AdKind.allCases.shuffled()
        setupBindings()
    }

    private func setupBindings() {
        articleRepository.allArticlesStatePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }
                allNewsState = state.map { articles in
                    self.feedBuilder.build(from: articles, adOrder: self.adOrder)
                }
            }
            .store(in: &cancellables)

        articleRepository.blockedPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] blocked in
                guard let self else { return }
                self.blocked = blocked
            }
            .store(in: &cancellables)

        articleRepository.favoritesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] favorites in
                guard let self else { return }
                self.favorites = favorites
            }
            .store(in: &cancellables)
    }

    func loadInitial() {
        guard !hasLoadedOnce else { return }
        hasLoadedOnce = true
        Task {
            do {
                try await articleRepository.loadInitial()
            } catch {
                await MainActor.run {
                    handleNetworkError(error)
                }
            }
        }
    }

    func refresh() async {
        adOrder.shuffle()
        do {
            try await articleRepository.refresh()
        } catch {
            await MainActor.run {
                handleNetworkError(error)
            }
        }
    }

    func manualRefresh() {
        isManualRefreshing = true
        Task {
            await refresh()
            await MainActor.run {
                isManualRefreshing = false
            }
        }
    }
    func loadNextPage() {
        Task { await articleRepository.loadNextPage() }
    }

    private func handleNetworkError(_ error: Error) {
        if let apiError = error as? APIError {
            switch apiError.displayKind {
            case .noInternet:
                alertState = .noInternet
            case .somethingWentWrong:
                alertState = .somethingWentWrong
            }
        } else {
            alertState = .somethingWentWrong
        }
    }

    func addToFavorites(_ article: Article) {
        Task {
            do {
                try await articleRepository.addToFavorites(article)
            } catch {
                await MainActor.run { alertState = .somethingWentWrong }
            }
        }
    }

    func removeFromFavorites(_ article: Article) {
        Task {
            do {
                try await articleRepository.removeFromFavorites(article)
            } catch {
                await MainActor.run { alertState = .somethingWentWrong }
            }
        }
    }

    func block(_ article: Article) {
        Task {
            do {
                try await articleRepository.block(article)
            } catch {
                await MainActor.run { alertState = .somethingWentWrong }
            }
        }
    }

    func unblock(_ article: Article) {
        Task {
            do {
                try await articleRepository.unblock(article)
            } catch {
                await MainActor.run { alertState = .somethingWentWrong }
            }
        }
    }

    func openInBrowser(_ article: Article) {
        UIApplication.shared.open(article.articleURL)
    }

    func handle(_ action: ArticleAction, for article: Article) {
        switch action {
        case .showInBrowser:
            openInBrowser(article)
        case .addToFavorites:
            alertState = .addToFavorites(article)
        case .removeFromFavorites:
            alertState = .removeFromFavorites(article)
        case .block:
            alertState = .block(article)
        case .unblock:
            alertState = .unblock(article)
        }
    }
}
