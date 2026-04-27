import Foundation

enum APIError: LocalizedError {
    case noInternet
    case invalidURL
    case serverError(Int)
    case decodingFailed(Error)
    case unknown

    enum ErrorDisplayKind {
        case noInternet
        case somethingWentWrong
    }

    var errorDescription: String? {
        switch self {
        case .noInternet:
            return "No internet connection."
        case .invalidURL:
            return "Invalid URL."
        case .serverError(let code):
            return "Server returned error with code: \(code)."
        case .decodingFailed(let error):
            return "Failed to decode data: \(error.localizedDescription)"
        case .unknown:
            return "Unknown error."
        }
    }

    var displayKind: ErrorDisplayKind {
        switch self {
        case .noInternet:
            return .noInternet
        default:
            return .somethingWentWrong
        }
    }
}
