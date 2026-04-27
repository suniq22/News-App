import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("News App")
                .font(.title)

            Button("Test API") {
                Task {
                    await testAPI()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func testAPI() async {
        let service = NewsAPIService()
        do {
            let result = try await service.fetchLatestNews(page: nil)
            print("✅ Loaded \(result.articles.count) articles")
            print("Next page token: \(result.nextPage ?? "none")")
            print("---")
            for article in result.articles {
                print("[\(article.category)] \(article.title)")
                print("  source: \(article.sourceName), iconURL: \(article.sourceIconURL?.absoluteString ?? "nil")")
                print("  date: \(article.publishedAt)")
                print("  link: \(article.articleURL)")
                print("")
            }
        } catch let error as APIError {
            print("❌ APIError: \(error.localizedDescription)")
            print("   displayKind: \(error.displayKind)")
        } catch {
            print("❌ Unexpected error: \(error)")
        }
    }
}

#Preview {
    ContentView()
}
