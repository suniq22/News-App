import CoreData
import Combine

protocol ArticleStorageServiceProtocol {
    var favoritesPublisher: AnyPublisher<[Article], Never> { get }
    var blockedPublisher: AnyPublisher<[Article], Never> { get }
    var hiddenIDsPublisher: AnyPublisher<Set<String>, Never> { get }

    func addToFavorites(_ article: Article) async throws
    func removeFromFavorites(_ article: Article) async throws
    func block(_ article: Article) async throws
    func unblock(_ article: Article) async throws
}

final class ArticleStorageService: ArticleStorageServiceProtocol {

    private let stack: CoreDataStack

    private let favoritesSubject = CurrentValueSubject<[Article], Never>([])
    private let blockedSubject = CurrentValueSubject<[Article], Never>([])
    private let hiddenIDsSubject = CurrentValueSubject<Set<String>, Never>([])

    private var cancellables = Set<AnyCancellable>()

    var favoritesPublisher: AnyPublisher<[Article], Never> {
        favoritesSubject.eraseToAnyPublisher()
    }

    var blockedPublisher: AnyPublisher<[Article], Never> {
        blockedSubject.eraseToAnyPublisher()
    }

    var hiddenIDsPublisher: AnyPublisher<Set<String>, Never> {
        hiddenIDsSubject.eraseToAnyPublisher()
    }

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
        setupObservers()
        reloadAll()
    }


    func addToFavorites(_ article: Article) async throws {
        try await stack.performBackgroundTask { context in
            let entity = self.findOrCreate(articleID: article.id, in: context)
            entity.update(from: article, status: .favorite)
        }
    }

    func removeFromFavorites(_ article: Article) async throws {
        try await stack.performBackgroundTask { context in
            try self.deleteEntity(articleID: article.id, in: context)
        }
    }

    func block(_ article: Article) async throws {
        try await stack.performBackgroundTask { context in
            let entity = self.findOrCreate(articleID: article.id, in: context)
            entity.update(from: article, status: .blocked)
        }
    }

    func unblock(_ article: Article) async throws {
        try await stack.performBackgroundTask { context in
            try self.deleteEntity(articleID: article.id, in: context)
        }
    }


    private func setupObservers() {
        NotificationCenter.default
            .publisher(for: .NSManagedObjectContextDidSave)
            .sink { [weak self] _ in
                self?.reloadAll()
            }
            .store(in: &cancellables)
    }

    private func reloadAll() {
        let favorites = fetch(status: .favorite, in: stack.viewContext)
        let blocked = fetch(status: .blocked, in: stack.viewContext)

        favoritesSubject.send(favorites)
        blockedSubject.send(blocked)

        let hiddenIDs = Set(favorites.map(\.id)).union(blocked.map(\.id))
        hiddenIDsSubject.send(hiddenIDs)
    }

    private func fetch(status: ArticleStatus, in context: NSManagedObjectContext) -> [Article] {
        let request = ArticleEntity.fetchRequest()
        request.predicate = NSPredicate(format: "status == %d", status.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "publishedAt", ascending: false)]

        do {
            let entities = try context.fetch(request)
            return entities.compactMap { $0.toArticle() }
        } catch {
            assertionFailure("Fetch error: \(error)")
            return []
        }
    }

    private func find(articleID: String, in context: NSManagedObjectContext) -> ArticleEntity? {
        let request = ArticleEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", articleID)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func findOrCreate(articleID: String, in context: NSManagedObjectContext) -> ArticleEntity {
        if let existing = find(articleID: articleID, in: context) {
            return existing
        }
        return ArticleEntity(context: context)
    }

    private func deleteEntity(articleID: String, in context: NSManagedObjectContext) throws {
        guard let entity = find(articleID: articleID, in: context) else { return }
        context.delete(entity)
    }
}
