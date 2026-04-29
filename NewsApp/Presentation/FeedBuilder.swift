protocol FeedBuilderProtocol {
    func build(from articles: [Article], adOrder: [AdKind]) -> [FeedItem]
}

struct FeedBuilder: FeedBuilderProtocol {
    func build(from articles: [Article], adOrder: [AdKind]) -> [FeedItem] {
        var result: [FeedItem] = []
        let adPositions: Set<Int> = [3, 6, 8]

        var adIndex = 0

        for article in articles {
            let position = result.count + 1

            if adPositions.contains(position) && adIndex < adOrder.count {
                result.append(.ad(adOrder[adIndex]))
                adIndex += 1
            }

            result.append(.article(article))
        }

        return result
    }
}
