import Foundation

struct Article: Identifiable {
    let id: String
    let title: String
    let category: String
    let publishedAt: Date
    let articleURL: URL
    let sourceIconURL: URL?
    let sourceName: String

}
