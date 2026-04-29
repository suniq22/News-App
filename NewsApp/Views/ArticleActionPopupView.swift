import SwiftUI
import Kingfisher

struct ArticleActionPopupView: View {
    let article: Article
    let availableActions: [ArticleAction]
    let onAction: (ArticleAction) -> Void
    @Binding var isPresented: Bool

    @State private var isExpanded = false
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture {
                    isPresented = false
                }

            VStack {
                Spacer()

                popupContent
                    .background {
                        if #available(iOS 26.0, *) {
                            Color.clear
                                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
                        } else {
                            LiquidGlassBackground(cornerRadius: 20)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: Color.black.opacity(0.2), radius: 20, y: 10)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                    .offset(y: max(0, dragOffset))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: isPresented)
    }
    

    private var popupContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            Capsule()
                .fill(Color.appGrey)
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.top, 6)
                .padding(.bottom, 12)
                .opacity(0.4)
                .background(Color.clear)
                .contentShape(Rectangle().inset(by: -20))
                .gesture(
                    DragGesture(coordinateSpace: .global)
                        .onChanged { value in
                            let translation = value.translation.height
                            if translation > 0 {
                                dragOffset = translation
                            } else {
                                dragOffset = 0
                            }
                        }
                        .onEnded { value in
                            if value.translation.height > 80 {
                                isPresented = false
                            } else {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    dragOffset = 0
                                }
                            }
                        }
                )

            if isExpanded {
                expandedPreview
            } else {
                compactPreview
            }

            ForEach(Array(availableActions.enumerated()), id: \.element) { index, action in
                Button {
                    isPresented = false
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        onAction(action)
                    }
                } label: {
                    HStack(spacing: 12) {
                        action.label
                            .foregroundStyle(action.isDestructive ? Color.red : Color.black)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }

                if index < availableActions.count - 1 {
                    Rectangle()
                        .fill(Color.appGrey)
                        .frame(height: 0.5)
                        .opacity(0.25)
                }
            }
        }
        .padding(.bottom, 8)
    }

    private var compactPreview: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appWhite)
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
                    .foregroundStyle(Color.appBlue)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)

                Text("\(article.category.capitalized) • \(DateFormatters.displayDate.string(from: article.publishedAt))")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.appGrey)
            }

            Spacer()

            Button {
                withAnimation(.spring(duration: 0.3)) {
                    isExpanded = true
                }
            } label: {
                Image(systemName: "arrow.down.left.and.arrow.up.right.square")
                    .foregroundStyle(Color.appGrey)
                    .font(.system(size: 16))
                    .padding(8)
                    .background(Color.appCardBg)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var expandedPreview: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(article.title)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.appBlue)
                    .multilineTextAlignment(.leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

                Button {
                    withAnimation(.spring(duration: 0.3)) {
                        isExpanded = false
                    }
                } label: {
                    Image(systemName: "arrow.up.right.and.arrow.down.left.square")
                        .foregroundStyle(Color.appGrey)
                        .font(.system(size: 16))
                        .padding(8)
                        .background(Color.appCardBg)
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 16)

            Text("\(article.category.capitalized) • \(DateFormatters.displayDate.string(from: article.publishedAt))")
                .font(.system(size: 14))
                .foregroundStyle(Color.appGrey)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.appWhite)
                    .frame(width: 90, height: 200)
                    .offset(x: -45)

                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.appWhite)
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .overlay {
                        if let url = article.sourceIconURL {
                            KFImage(url)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 110, height: 110)
                        } else {
                            Image(systemName: "doc.richtext.fill")
                                .foregroundStyle(Color.appBlue)
                                .font(.system(size: 90))
                        }
                    }

                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.appWhite)
                    .frame(width: 90, height: 200)
                    .offset(x: 45)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 12)
    }
}
