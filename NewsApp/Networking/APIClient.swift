import Foundation

protocol APIClientProtocol {
    func request(_ endpoint: APIEndpoint) async throws -> Data
}

final class APIClient: APIClientProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func request(_ endpoint: APIEndpoint) async throws -> Data {
        let urlRequest: URLRequest

        do {
            urlRequest = try endpoint.makeURLRequest()
        } catch {
            throw APIError.invalidURL
        }

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await URLSession.shared.data(for: urlRequest)
        } catch let urlError as URLError where urlError.code == .notConnectedToInternet {
            throw APIError.noInternet
        } catch {
            throw APIError.unknown
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.unknown
        }

        let code = httpResponse.statusCode
        guard (200...299).contains(code) else {
            throw APIError.serverError(httpResponse.statusCode)
        }

        return data
    }
}
