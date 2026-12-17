import UIKit

final class AuthViewController: UIViewController {
    
    private let isLoginMode: Bool
    
    private let loginField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Логин"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let passwordField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Пароль"
        tf.borderStyle = .roundedRect
        tf.isSecureTextEntry = true
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private lazy var actionButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(isLoginMode ? "Войти" : "Зарегистрироваться", for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        btn.addTarget(self, action: #selector(handleAction), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    init(isLoginMode: Bool) {
        self.isLoginMode = isLoginMode
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = isLoginMode ? "Вход" : "Регистрация"
        setupLayout()
    }
    
    private func setupLayout() {
        let stack = UIStackView(arrangedSubviews: [loginField, passwordField, actionButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            loginField.heightAnchor.constraint(equalToConstant: 44),
            passwordField.heightAnchor.constraint(equalToConstant: 44),
            actionButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    @objc private func handleAction() {
        let login = loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        guard !login.isEmpty, !password.isEmpty else {
            showAlert(title: "Ошибка", message: "Заполните логин и пароль")
            return
        }
        
        if isLoginMode {
            if StorageManager.shared.validateCredentials(login: login, password: password) {
                openProductsScreen()
            } else {
                showAlert(title: "Ошибка входа", message: "Неверный логин или пароль")
            }
        } else {
            StorageManager.shared.saveCredentials(login: login, password: password)
            openProductsScreen()
        }
    }
    
    private func openProductsScreen() {
        if let sceneDelegate = view.window?.windowScene?.delegate as? SceneDelegate {
            sceneDelegate.switchToProducts()
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "ОК", style: .default))
        present(alert, animated: true)
    }
}
