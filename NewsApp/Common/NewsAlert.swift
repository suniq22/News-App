enum NewsAlert: Identifiable {
    case noInternet
    case somethingWentWrong
    case addToFavorites(Article)
    case removeFromFavorites(Article)
    case block(Article)
    case unblock(Article)

    var id: String {
        switch self {
        case .noInternet:              return "noInternet"
        case .somethingWentWrong:      return "somethingWentWrong"
        case .addToFavorites(let a):   return "addToFavorites_\(a.id)"
        case .removeFromFavorites(let a): return "removeFromFavorites_\(a.id)"
        case .block(let a):            return "block_\(a.id)"
        case .unblock(let a):          return "unblock_\(a.id)"
        }
    }
}
