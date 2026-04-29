import SwiftUI

enum ArticleAction: CaseIterable {
    case showInBrowser
    case addToFavorites
    case removeFromFavorites
    case block
    case unblock

    var label: some View {
        switch self {
        case .showInBrowser:
            Label("action.show_in_browser", systemImage: "arrow.up.right.circle")
        case .addToFavorites:
            Label("action.add_favorites", systemImage: "heart")
        case .removeFromFavorites:
            Label("action.remove_favorites", systemImage: "heart.slash")
        case .block:
            Label("action.block", systemImage: "nosign")
        case .unblock:
            Label("action.unblock", systemImage: "lock.open")
        }
    }

    var isDestructive: Bool {
        self == .block || self == .unblock
    }
}
