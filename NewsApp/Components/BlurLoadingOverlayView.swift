import SwiftUI

struct BlurLoadingOverlayView: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(.regularMaterial)
                .ignoresSafeArea()

            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(1.4)
        }
        .transition(.opacity)
    }
}
