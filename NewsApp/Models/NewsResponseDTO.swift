struct NewsResponseDTO: Decodable {
    let status: String?
    let totalResults: Int?
    let results: [ArticleDTO]?
    let nextPage: String?
}
