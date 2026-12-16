import Foundation
import SwiftUI

enum AppScreen {
    case registration
    case login
    case products
}

final class AppState: ObservableObject {
    @Published var screen: AppScreen
    
    init() {
        self.screen = StorageManager.shared.hasCredentials ? .login : .registration
    }
    
    func openProducts() {
        screen = .products
    }
    
    // Выход из профиля без сброса данных -> экран входа
    func logoutWithoutClearing() {
        screen = .login
    }
    
    // Сброс регистрации / выход при загрузке -> очистка всех данных и экран регистрации
    func resetRegistration() {
        StorageManager.shared.clearAllData()
        screen = .registration
    }
}

struct Product: Codable, Identifiable {
    let id: Int
    let title: String
    let price: Double
    let category: String
}

struct UserProfile: Codable {
    var firstName: String = ""
    var lastName: String = ""
    var phone: String = ""
    var notes: String = ""
    var photoData: Data? = nil
    var fallbackEmoji: String = ["🦊", "🐼", "🦁", "🐸", "🐨", "🐙", "🦄"].randomElement() ?? "😀"
}

enum PhoneValidator {
    /// Проверяет российский номер телефона: начинается с +7 или 8 и содержит ровно 11 цифр
    static func isValidRussianPhone(_ phone: String) -> Bool {
        let trimmed = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        // Разрешаем +, пробелы, скобки и дефисы, но проверяем структуру и количество цифр
        let allowedChars = CharacterSet(charactersIn: "+0123456789 ()-")
        guard trimmed.unicodeScalars.allSatisfy({ allowedChars.contains($0) }) else {
            return false
        }
        
        let digitsOnly = trimmed.filter { $0.isNumber }
        guard digitsOnly.count == 11 else { return false }
        
        if trimmed.hasPrefix("+7") && digitsOnly.hasPrefix("7") {
            return true
        }
        if trimmed.hasPrefix("8") && digitsOnly.hasPrefix("8") {
            return true
        }
        return false
    }
}

final class StorageManager {
    static let shared = StorageManager()
    private let defaults = UserDefaults.standard
    
    private let loginKey = "user_login"
    private let passwordKey = "user_password"
    private let sortKey = "is_sorted_ascending"
    private let profileKey = "user_profile_data"
    
    private init() {}
    
    var hasCredentials: Bool {
        defaults.string(forKey: loginKey) != nil && defaults.string(forKey: passwordKey) != nil
    }
    
    func saveCredentials(login: String, password: String) {
        defaults.set(login, forKey: loginKey)
        defaults.set(password, forKey: passwordKey)
    }
    
    func validateCredentials(login: String, password: String) -> Bool {
        defaults.string(forKey: loginKey) == login && defaults.string(forKey: passwordKey) == password
    }
    
    var isSortedAscending: Bool {
        get {
            if defaults.object(forKey: sortKey) == nil { return true }
            return defaults.bool(forKey: sortKey)
        }
        set {
            defaults.set(newValue, forKey: sortKey)
        }
    }
    
    func loadProfile() -> UserProfile {
        guard let data = defaults.data(forKey: profileKey),
              let profile = try? JSONDecoder().decode(UserProfile.self, from: data) else {
            let newProfile = UserProfile()
            saveProfile(newProfile)
            return newProfile
        }
        return profile
    }
    
    func saveProfile(_ profile: UserProfile) {
        if let data = try? JSONEncoder().encode(profile) {
            defaults.set(data, forKey: profileKey)
        }
    }
    
    func clearAllData() {
        defaults.removeObject(forKey: loginKey)
        defaults.removeObject(forKey: passwordKey)
        defaults.removeObject(forKey: sortKey)
        defaults.removeObject(forKey: profileKey)
    }
}
