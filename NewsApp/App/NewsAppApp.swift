import SwiftUI

@main
struct NewsAppApp: App {

    init() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.appBackground)
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Color.appBlack)
        ]
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(Color.appBlack)
        ]
        appearance.shadowColor = .clear
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance

    }

    var body: some Scene {
        WindowGroup {
            NewsView(viewModel: DIContainer.shared.newsViewModel)
                .preferredColorScheme(.light)
        }
    }
}
