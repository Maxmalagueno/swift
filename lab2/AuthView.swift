import SwiftUI

struct AuthView: View {
    @EnvironmentObject var appState: AppState
    let isLoginMode: Bool
    
    @State private var login: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                TextField("Логин", text: $login)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                
                SecureField("Пароль", text: $password)
                    .textFieldStyle(.roundedBorder)
                
                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundColor(.red)
                }
                
                Button(isLoginMode ? "Войти" : "Зарегистрироваться") {
                    handleAction()
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 8)
            }
            .padding(.horizontal, 32)
            .navigationTitle(isLoginMode ? "Вход" : "Регистрация")
        }
    }
    
    private func handleAction() {
        let trimmedLogin = login.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPass = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedLogin.isEmpty, !trimmedPass.isEmpty else {
            errorMessage = "Введите логин и пароль"
            return
        }
        
        if isLoginMode {
            if StorageManager.shared.validateCredentials(login: trimmedLogin, password: trimmedPass) {
                errorMessage = nil
                appState.openProducts()
            } else {
                errorMessage = "Неверный логин или пароль"
            }
        } else {
            StorageManager.shared.saveCredentials(login: trimmedLogin, password: trimmedPass)
            errorMessage = nil
            appState.openProducts()
        }
    }
}
