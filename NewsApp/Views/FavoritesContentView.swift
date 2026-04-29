import SwiftUI

struct FavoritesContentView: View {
    var viewModel: NewsViewModel
    let onMenuTap: (Article, [ArticleAction]) -> Void

    var body: some View {
        if viewModel.favorites.isEmpty {
            emptyView
        } else {
            listView
        }
    }

    private var emptyView: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "heart.circle.fill")
                .foregroundStyle(Color.appBlue)
                .font(.system(size: 40))
            Text("empty.no_favorites")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.appBlack)
            Spacer()
        }
    }

    private var listView: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.favorites) { article in
                    ArticleRowView(
                        article: article,
                        availableActions: [.showInBrowser, .removeFromFavorites, .block],
                        onAction: { viewModel.handle($0, for: article) },
                        onMenuTap: {
                            onMenuTap(article, [.showInBrowser, .removeFromFavorites, .block])
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }
}
