import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        let window = UIWindow(windowScene: windowScene)
        self.window = window
        
        let isLoginMode = StorageManager.shared.hasCredentials
        let authVC = AuthViewController(isLoginMode: isLoginMode)
        window.rootViewController = UINavigationController(rootViewController: authVC)
        window.makeKeyAndVisible()
    }
    
    func switchToProducts() {
        let productsVC = ProductsViewController()
        let nav = UINavigationController(rootViewController: productsVC)
        window?.rootViewController = nav
    }
    
    // Выход из профиля БЕЗ сброса данных -> экран Входа
    func logoutWithoutClearing() {
        let authVC = AuthViewController(isLoginMode: true)
        let nav = UINavigationController(rootViewController: authVC)
        window?.rootViewController = nav
    }
    
    // Полный сброс регистрации -> очистка ВСЕХ данных и экран Регистрации
    func logoutAndSwitchToRegistration() {
        StorageManager.shared.clearAllData()
        let authVC = AuthViewController(isLoginMode: false)
        let nav = UINavigationController(rootViewController: authVC)
        window?.rootViewController = nav
    }
}
