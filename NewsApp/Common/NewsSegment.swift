enum NewsSegment: String, CaseIterable, Hashable, Identifiable {
    case all = "segment.all"
    case favorites = "segment.favorites"
    case blocked = "segment.blocked"

    var id: Self { self }

    var title: String {
        rawValue
    }
}
