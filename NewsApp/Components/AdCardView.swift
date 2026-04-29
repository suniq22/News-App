import SwiftUI

struct AdCardView: View {
    let kind: AdKind
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            adContent
            adButton
        }
        .padding(.horizontal, 12)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .background(Color.appWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private var adContent: some View {
        switch kind {
        case .allNewsInOnePlace:
            VStack(spacing: 6) {
                Text(LocalizedStringKey(kind.title))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appBlack)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text(LocalizedStringKey(kind.subtitle ?? ""))
                    .font(.system(size: 14))
                    .foregroundStyle(Color.appGrey)
                    .multilineTextAlignment(.center)
            }

        case .beFirstToKnow:
            VStack(spacing: 6) {
                Image(systemName: "star.circle.fill")
                    .foregroundStyle(Color.appBlue)
                    .font(.system(size: 24))
                Text(LocalizedStringKey(kind.title))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appBlack)
                    .multilineTextAlignment(.center)
            }

        case .readLearnShare:
            VStack(spacing: 6) {
                Text(LocalizedStringKey(kind.title))
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.appBlack)
                    .multilineTextAlignment(.center)
                Text(LocalizedStringKey(kind.subtitle ?? ""))
                    .font(.system(size: 14))
                    .foregroundStyle(Color.appGrey)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var adButton: some View {
        Button {
            onTap()
        } label: {
            ZStack {
                Text(LocalizedStringKey(kind.buttonTitle))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)

                if !kind.buttonIcon.isEmpty {
                    HStack {
                        Spacer()
                        Image(systemName: kind.buttonIcon)
                            .foregroundStyle(.white)
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.vertical, 14)
            .background(Color.appBlue)
            .clipShape(Capsule())
        }
    }
}
