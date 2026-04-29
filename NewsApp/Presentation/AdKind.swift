enum AdKind: String, CaseIterable {
    case allNewsInOnePlace
    case beFirstToKnow
    case readLearnShare

    var buttonTitle: String {
        switch self {
        case .allNewsInOnePlace: return "ad.all_news.button"
        case .beFirstToKnow:     return "ad.be_first.button"
        case .readLearnShare:    return "ad.read_learn.button"
        }
    }

    var buttonIcon: String {
        switch self {
        case .allNewsInOnePlace: return "arrow.right"
        case .beFirstToKnow:     return "arrow.up.right"
        case .readLearnShare:    return ""
        }
    }

    var title: String {
        switch self {
        case .allNewsInOnePlace: return "ad.all_news.title"
        case .beFirstToKnow:     return "ad.be_first.title"
        case .readLearnShare:    return "ad.read_learn.title"
        }
    }

    var subtitle: String? {
        switch self {
        case .allNewsInOnePlace: return "ad.all_news.subtitle"
        case .beFirstToKnow:     return nil
        case .readLearnShare:    return "ad.read_learn.subtitle"
        }
    }
}
