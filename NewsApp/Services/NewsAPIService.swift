import Foundation

protocol NewsAPIServiceProtocol {
    func fetchLatestNews(page: String?) async throws -> (articles: [Article], nextPage: String?)
 }

final class NewsAPIService: NewsAPIServiceProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol =  APIClient()) {
        self.apiClient = apiClient
    }

    func fetchLatestNews(page: String?) async throws -> (articles: [Article], nextPage: String?) {
        let endpoint = NewsEndpoint.latest(page: page)
        let data = try await apiClient.request(endpoint)

        let response: NewsResponseDTO
        do {
            response = try JSONDecoder().decode(NewsResponseDTO.self, from: data)
        } catch {
            throw APIError.decodingFailed(error)
        }

        let articles = response.results?.compactMap { $0.toDomain() }
        let nextPage = response.nextPage

        return (articles: articles ?? [], nextPage: nextPage)

    }
}
