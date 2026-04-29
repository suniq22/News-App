import SwiftUI
import Kingfisher

struct ArticleRowView: View {
    let article: Article
    let availableActions: [ArticleAction]
    let onAction: (ArticleAction) -> Void
    let onMenuTap: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCyanBlue)
                .frame(width: 48, height: 48)
                .overlay {
                    if let url = article.sourceIconURL {
                        KFImage(url)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 28, height: 28)
                    } else {
                        Image(systemName: "doc.richtext.fill")
                            .foregroundStyle(Color.appBlue)
                            .font(.system(size: 24))
                    }
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(article.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appBlack)
                    .multilineTextAlignment(.leading)

                Text("\(article.category.capitalized) • \(DateFormatters.displayDate.string(from: article.publishedAt))")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.appGrey)
            }

            Spacer()

            Button {
                onMenuTap()
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(Color.appGrey)
                    .font(.system(size: 20))
            }
        }
        .padding(12)
        .background(Color.appWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
