import SwiftUI

struct NewsView: View {
    @State var viewModel: NewsViewModel
    @State private var selectedArticle: Article? = nil
    @State private var selectedActions: [ArticleAction] = []
    @State private var selectedAd: AdKind? = nil
    @State private var showAdSheet = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $viewModel.selectedSegment) {
                    ForEach(NewsSegment.allCases) { segment in
                        Text(LocalizedStringKey(segment.title)).tag(segment)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                switch viewModel.selectedSegment {
                case .all:
                    AllNewsContentView(
                        viewModel: viewModel,
                        onMenuTap: { article, actions in
                            selectedActions = actions
                            selectedArticle = article
                        },
                        onAdTap: { kind in
                            selectedAd = kind
                            if kind == .readLearnShare {
                                showAdSheet = true
                            }
                        }
                    )
                case .favorites:
                    FavoritesContentView(
                        viewModel: viewModel,
                        onMenuTap: { article, actions in
                            selectedActions = actions
                            selectedArticle = article
                        }
                    )
                case .blocked:
                    BlockedContentView(
                        viewModel: viewModel,
                        onMenuTap: { article, actions in
                            selectedActions = actions
                            selectedArticle = article
                        }
                    )
                }
            }
            .background(Color.appBackground.ignoresSafeArea())
            .navigationTitle("nav.news")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(isPresented: Binding(
                get: { selectedAd == .allNewsInOnePlace },
                set: { if !$0 { selectedAd = nil } }
            )) {
                if let kind = selectedAd {
                    AdDetailView(kind: kind)
                }
            }
            .sheet(isPresented: Binding(
                get: { selectedAd == .beFirstToKnow },
                set: { if !$0 { selectedAd = nil } }
            ), onDismiss: {
                selectedAd = nil
            }) {
                AdDetailView(kind: .beFirstToKnow)
                    .presentationDragIndicator(.visible)
            }
            .fullScreenCover(isPresented: Binding(
                get: { selectedAd == .readLearnShare },
                set: { if !$0 { selectedAd = nil } }
            ), onDismiss: {
                selectedAd = nil
            }) {
                NavigationStack {
                    AdDetailView(kind: .readLearnShare)
                }
            }
        }
        .overlay {
            if viewModel.isManualRefreshing {
                BlurLoadingOverlayView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.isManualRefreshing)
        .overlay {
            if let article = selectedArticle {
                ArticleActionPopupView(
                    article: article,
                    availableActions: selectedActions,
                    onAction: { action in
                        selectedArticle = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            viewModel.handle(action, for: article)
                        }
                    },
                    isPresented: Binding(
                        get: { selectedArticle != nil },
                        set: { if !$0 { selectedArticle = nil } }
                    )
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: selectedArticle != nil)
        .overlay {
            if let alertState = viewModel.alertState {
                switch alertState {
                case .noInternet:
                    CustomAlertView(
                        title: "alert.no_internet.title",
                        message: "alert.no_internet.message",
                        primaryButtonTitle: "button.ok",
                        isDestructive: false,
                        onPrimary: { viewModel.alertState = nil },
                        onCancel: nil
                    )
                case .somethingWentWrong:
                    CustomAlertView(
                        title: "alert.something_wrong.title",
                        message: nil,
                        primaryButtonTitle: "button.ok",
                        isDestructive: false,
                        onPrimary: { viewModel.alertState = nil },
                        onCancel: nil
                    )
                case .addToFavorites(let article):
                    CustomAlertView(
                        title: "alert.add_favorites.title",
                        message: nil,
                        primaryButtonTitle: "button.add",
                        isDestructive: false,
                        onPrimary: {
                            viewModel.addToFavorites(article)
                            viewModel.alertState = nil
                        },
                        onCancel: { viewModel.alertState = nil }
                    )
                case .removeFromFavorites(let article):
                    CustomAlertView(
                        title: "alert.remove_favorites.title",
                        message: nil,
                        primaryButtonTitle: "button.delete",
                        isDestructive: true,
                        onPrimary: {
                            viewModel.removeFromFavorites(article)
                            viewModel.alertState = nil
                        },
                        onCancel: { viewModel.alertState = nil }
                    )
                case .block(let article):
                    CustomAlertView(
                        title: "alert.block.title",
                        message: nil,
                        primaryButtonTitle: "action.block",
                        isDestructive: true,
                        onPrimary: {
                            viewModel.block(article)
                            viewModel.alertState = nil
                        },
                        onCancel: { viewModel.alertState = nil }
                    )
                case .unblock(let article):
                    CustomAlertView(
                        title: "alert.unblock.title",
                        message: nil,
                        primaryButtonTitle: "button.yes",
                        isDestructive: false,
                        onPrimary: {
                            viewModel.unblock(article)
                            viewModel.alertState = nil
                        },
                        onCancel: { viewModel.alertState = nil }
                    )
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.alertState != nil)
        .onAppear {
            viewModel.loadInitial()
        }
    }
}
