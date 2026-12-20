import SwiftUI

struct RootView: View {
    @EnvironmentObject private var secret: SecretStore

    var body: some View {
        ZStack {
            BankHomeView()
                .blur(radius: secret.isUnlocked ? 14 : 0)
                .allowsHitTesting(!secret.isUnlocked)

            if secret.isUnlocked {
                VaultView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .animation(.easeInOut(duration: 0.22), value: secret.isUnlocked)
    }
}
