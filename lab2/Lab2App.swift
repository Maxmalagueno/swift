import SwiftUI

@main
struct Lab2App: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            switch appState.screen {
            case .registration:
                AuthView(isLoginMode: false)
                    .environmentObject(appState)
            case .login:
                AuthView(isLoginMode: true)
                    .environmentObject(appState)
            case .products:
                ProductsView()
                    .environmentObject(appState)
            }
        }
    }
}
