import SwiftUI

@main
struct NovaBankApp: App {
    @StateObject private var expenseStore = ExpenseStore()
    @StateObject private var secretStore = SecretStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(expenseStore)
                .environmentObject(secretStore)
                .preferredColorScheme(.dark)
                .tint(.vaultMint)
        }
        .onChange(of: scenePhase) { phase in
            if phase != .active {
                secretStore.isUnlocked = false
            }
        }
    }
}
