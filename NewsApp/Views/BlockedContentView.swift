import SwiftUI

struct BlockedContentView: View {
    var viewModel: NewsViewModel
    let onMenuTap: (Article, [ArticleAction]) -> Void

    var body: some View {
        if viewModel.blocked.isEmpty {
            emptyView
        } else {
            listView
        }
    }

    private var emptyView: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "nosign")
                .foregroundStyle(Color.appBlue)
                .font(.system(size: 40))
            Text("empty.no_blocked")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.appBlack)
            Spacer()
        }
    }

    private var listView: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(viewModel.blocked) { article in
                    ArticleRowView(
                        article: article,
                        availableActions: [.showInBrowser, .addToFavorites, .unblock],
                        onAction: { viewModel.handle($0, for: article) },
                        onMenuTap: {
                            onMenuTap(article, [.showInBrowser, .addToFavorites, .unblock])
                        }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }
}
