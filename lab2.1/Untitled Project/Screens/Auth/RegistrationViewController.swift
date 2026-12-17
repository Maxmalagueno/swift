import UIKit

final class RegistrationViewController: UIViewController, UITextFieldDelegate {
    private let loginField = UITextField()
    private let passwordField = UITextField()
    private let registrationButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Регистрация"
        setupFields()
        setupLayout()
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }

    private func setupFields() {
        loginField.placeholder = "Логин"
        loginField.borderStyle = .roundedRect
        loginField.autocapitalizationType = .none
        loginField.translatesAutoresizingMaskIntoConstraints = false
        loginField.textContentType = .username
        loginField.returnKeyType = .next
        loginField.delegate = self

        passwordField.placeholder = "Пароль"
        passwordField.borderStyle = .roundedRect
        passwordField.isSecureTextEntry = true
        passwordField.translatesAutoresizingMaskIntoConstraints = false
        passwordField.textContentType = .newPassword
        passwordField.returnKeyType = .done
        passwordField.delegate = self

        registrationButton.setTitle("Зарегистрироваться", for: .normal)
        registrationButton.translatesAutoresizingMaskIntoConstraints = false
        registrationButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)
    }

    private func setupLayout() {
        [loginField, passwordField, registrationButton].forEach(view.addSubview)
        NSLayoutConstraint.activate([
            loginField.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor, constant: -40),
            loginField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            loginField.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            loginField.heightAnchor.constraint(equalToConstant: 44),
            passwordField.topAnchor.constraint(equalTo: loginField.bottomAnchor, constant: 12),
            passwordField.leadingAnchor.constraint(equalTo: loginField.leadingAnchor),
            passwordField.trailingAnchor.constraint(equalTo: loginField.trailingAnchor),
            passwordField.heightAnchor.constraint(equalToConstant: 44),
            registrationButton.topAnchor.constraint(equalTo: passwordField.bottomAnchor, constant: 20),
            registrationButton.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
            registrationButton.bottomAnchor.constraint(lessThanOrEqualTo: view.keyboardLayoutGuide.topAnchor, constant: -16)
        ])
    }

    @objc private func registerTapped() {
        let login = loginField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordField.text ?? ""
        guard !login.isEmpty, !password.isEmpty else {
            let alert = UIAlertController(title: "Ошибка", message: "Введите логин и пароль", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .default))
            present(alert, animated: true)
            return
        }
        AuthStorage.shared.save(login: login, password: password)
        navigationController?.pushViewController(LoadingViewController(), animated: true)
    }

    @objc private func dismissKeyboard() { view.endEditing(true) }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == loginField { passwordField.becomeFirstResponder() }
        else { textField.resignFirstResponder() }
        return true
    }
}
