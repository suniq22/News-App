import SwiftUI

struct AdDetailView: View {
    let kind: AdKind
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()

            VStack {
                Spacer()

                if kind == .beFirstToKnow {
                    Image(systemName: "star.circle.fill")
                        .foregroundStyle(Color.appBlue)
                        .font(.system(size: 60))
                        .padding(.bottom, 16)
                }

                if kind != .allNewsInOnePlace {
                    Text(LocalizedStringKey(kind.title))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Color.appBlack)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                if let subtitle = kind.subtitle {
                    Text(LocalizedStringKey(subtitle))
                        .font(.system(size: 16))
                        .foregroundStyle(Color.appGrey)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 8)
                }

                Spacer()
            }
        }
        .navigationTitle(kind == .allNewsInOnePlace ? "ad.all_news.title" : "")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(kind == .allNewsInOnePlace ? .visible : .hidden, for: .navigationBar)
        .toolbarColorScheme(.light, for: .navigationBar)
        .toolbar {
            if kind == .allNewsInOnePlace {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(Color.appBlack)
                            .font(.system(size: 16, weight: .bold))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .overlay(alignment: .top) {
            if kind == .beFirstToKnow {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 40, height: 40)
                            Image(systemName: "xmark")
                                .foregroundStyle(Color.appBlack)
                                .font(.system(size: 15, weight: .bold))
                        }
                    }

                    Spacer()

                    Button { } label: {
                        ZStack {
                            Circle()
                                .fill(Color.appBlue)
                                .frame(width: 40, height: 40)
                            Image(systemName: "arrow.up")
                                .foregroundStyle(.white)
                                .font(.system(size: 17, weight: .bold))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

            } else if kind == .readLearnShare {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(Color.appBlack)
                            .font(.system(size: 16, weight: .medium))
                            .frame(width: 40, height: 40)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
    }
}
