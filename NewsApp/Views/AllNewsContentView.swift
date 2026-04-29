import SwiftUI

struct AllNewsContentView: View {
    var viewModel: NewsViewModel
    let onMenuTap: (Article, [ArticleAction]) -> Void
    let onAdTap: (AdKind) -> Void

    var body: some View {
        switch viewModel.allNewsState {
        case .idle, .loading:
            loadingView
        case .empty:
            emptyView
        case .error(let error):
            errorView(error)
        case .loaded(let items):
            feedView(items)
        }
    }

    private var loadingView: some View {
        VStack {
            ProgressView()
            Spacer()
        }
        .padding(.top, 40)
    }

    private var emptyView: some View {
        placeholderView(
            icon: "exclamationmark.circle.fill",
            title: "empty.no_results"
        )
    }

    private func errorView(_ error: Error) -> some View {
        placeholderView(
            icon: "exclamationmark.circle.fill",
            title: "empty.no_results"
        )
    }

    private func placeholderView(icon: String, title: String) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: icon)
                .foregroundStyle(Color.appBlue)
                .font(.system(size: 40))
            Text(LocalizedStringKey(title))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.appBlack)
            Button {
                viewModel.manualRefresh()
            } label: {
                ZStack {
                    Text("button.refresh")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)

                    HStack {
                        Spacer()
                        Image(systemName: "arrow.clockwise")
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.vertical, 14)
                .background(Color.appBlue)
                .clipShape(Capsule())
            }
            .padding(.horizontal, 54)
            Spacer()
        }
    }

    private func feedView(_ items: [FeedItem]) -> some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    Group {
                        switch item {
                        case .article(let article):
                            ArticleRowView(
                                article: article,
                                availableActions: [.showInBrowser, .addToFavorites, .block],
                                onAction: { viewModel.handle($0, for: article) },
                                onMenuTap: {
                                    onMenuTap(article, [.showInBrowser, .addToFavorites, .block])
                                }
                            )
                        case .ad(let kind):
                            AdCardView(kind: kind) {
                                onAdTap(kind)
                            }
                                .padding(.vertical, 4)
                        }
                    }
                    .onAppear {
                        if index == items.count - 3 {
                            viewModel.loadNextPage()
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
}
