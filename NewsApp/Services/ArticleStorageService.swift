import CoreData
import Combine

protocol ArticleStorageServiceProtocol {
    var favoritesPublisher: AnyPublisher<[Article], Never> { get }
    var blockedPublisher: AnyPublisher<[Article], Never> { get }
    var hiddenIDsPublisher: AnyPublisher<Set<String>, Never> { get }

    func addToFavorites(_ article: Article) throws
    func removeFromFavorites(_ article: Article) throws
    func block(_ article: Article) throws
    func unblock(_ article: Article) throws
}

final class ArticleStorageService: ArticleStorageServiceProtocol {

    private let stack: CoreDataStack

    private let favoritesSubject = CurrentValueSubject<[Article], Never>([])
    private let blockedSubject = CurrentValueSubject<[Article], Never>([])
    private let hiddenIDsSubject = CurrentValueSubject<Set<String>, Never>([])

    private var cancellables: Set<AnyCancellable> = []

    var favoritesPublisher: AnyPublisher<[Article], Never> { favoritesSubject.eraseToAnyPublisher()
    }

    var blockedPublisher: AnyPublisher<[Article], Never> {
        blockedSubject.eraseToAnyPublisher()
    }

    var hiddenIDsPublisher: AnyPublisher<Set<String>, Never> {
        hiddenIDsSubject.eraseToAnyPublisher()
    }
    
    init(stack: CoreDataStack = CoreDataStack.shared) {
        self.stack = stack
        setupObservers()
        reloadAll()
    }

    func addToFavorites(_ article: Article) throws {
        let entity = findOrCreate(articleID: article.id)
        entity.update(from: article, status: .favorite)
        try stack.saveContext()
    }

    func removeFromFavorites(_ article: Article) throws {
        try deleteEntity(article.id)
    }

    func block(_ article: Article) throws {
        let entity = findOrCreate(articleID: article.id)
        entity.update(from: article, status: .blocked)
        try stack.saveContext()
    }

    func unblock(_ article: Article) throws {
        try deleteEntity(article.id)
    }

    private func fetch(status: ArticleStatus) -> [Article] {
        let request = ArticleEntity.fetchRequest()
        request.predicate = NSPredicate(format: "status == %d", status.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "publishedAt", ascending: false)]

        do {
            let result = try stack.viewContext.fetch(request)
            return result.compactMap { $0.toArticle() }
        } catch {
            assertionFailure("Fetch error: \(error)")
            return []
        }
    }

    private func setupObservers() {
        NotificationCenter.default
            .publisher(for: .NSManagedObjectContextDidSave, object: stack.viewContext)
            .sink { [weak self] _ in
                self?.reloadAll()
            }
            .store(in: &cancellables)
    }

    private func reloadAll() {
        let favorites = fetch(status: .favorite)
        let blocked = fetch(status: .blocked)

        favoritesSubject.send(favorites)
        blockedSubject.send(blocked)

        let hiddenIDs: Set<String> = Set(favorites.map(\.id)).union(Set(blocked.map(\.id)))
        hiddenIDsSubject.send(hiddenIDs)
    }

    private func find(articleID: String) -> ArticleEntity? {
        let request = ArticleEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", articleID)
        return try? stack.viewContext.fetch(request).first
    }

    private func findOrCreate(articleID: String) -> ArticleEntity {
        if let existing = find(articleID: articleID) {
            return existing
        }
        return ArticleEntity(context: stack.viewContext)
    }

    private func deleteEntity(_ articleID: String) throws {
        guard let entity = find(articleID: articleID) else { return }
        stack.viewContext.delete(entity)
        try stack.saveContext()
    }

}
