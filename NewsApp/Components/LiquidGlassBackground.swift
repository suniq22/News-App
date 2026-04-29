import SwiftUI

struct LiquidGlassBackground: View {
    var cornerRadius: CGFloat = 20

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.ultraThinMaterial)

            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.appWhite.opacity(0.15),
                            Color.appWhite.opacity(0.02),
                            Color.appWhite.opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.plusLighter)

            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.appWhite.opacity(0.25),
                            Color.appWhite.opacity(0.0)
                        ],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                .blendMode(.plusLighter)
                .opacity(0.4)

            RoundedRectangle(cornerRadius: cornerRadius)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.appWhite.opacity(0.6),
                            Color.appWhite.opacity(0.15),
                            Color.appWhite.opacity(0.4),
                            Color.appWhite.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )

            RoundedRectangle(cornerRadius: cornerRadius - 0.5)
                .strokeBorder(
                    Color.appWhite.opacity(0.1),
                    lineWidth: 0.5
                )
                .padding(0.5)
        }
    }
}
