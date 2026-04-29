import SwiftUI

struct CustomAlertView: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey?
    let primaryButtonTitle: LocalizedStringKey
    let isDestructive: Bool
    let onPrimary: () -> Void
    let onCancel: (() -> Void)?

    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.black)
                        .multilineTextAlignment(.center)

                    if let message {
                        Text(message)
                            .font(.system(size: 14))
                            .foregroundStyle(Color.appGrey)
                            .multilineTextAlignment(.center)
                    }
                }

                if let onCancel {
                    HStack(spacing: 12) {
                        Button {
                            onCancel()
                        } label: {
                            Text("button.cancel")
                                .font(.system(size: 16, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.white.opacity(0.4))
                                .clipShape(Capsule())
                                .foregroundStyle(Color.black)
                        }

                        Button {
                            onPrimary()
                        } label: {
                            Text(primaryButtonTitle)
                                .font(.system(size: 16, weight: .medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(isDestructive ? Color.white.opacity(0.4) : Color.appBlue)
                                .clipShape(Capsule())
                                .foregroundStyle(isDestructive ? Color.red : Color.white)
                        }
                    }
                } else {
                    Button {
                        onPrimary()
                    } label: {
                        Text(primaryButtonTitle)
                            .font(.system(size: 16, weight: .medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.appBlue)
                            .clipShape(Capsule())
                            .foregroundStyle(Color.white)
                    }
                }
            }
            .padding(24)
            .background {
                if #available(iOS 26.0, *) {
                    Color.clear
                        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 20))
                } else {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal, 40)
        }
    }
}
