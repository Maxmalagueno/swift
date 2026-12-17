import Foundation

struct Product: Codable {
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
    /// Проверяет российский номер: начинается с +7 или 8 и содержит ровно 11 цифр
    static func isValidRussianPhone(_ phone: String) -> Bool {
        let trimmed = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowedChars = CharacterSet(charactersIn: "+0123456789 ()-")
        guard trimmed.unicodeScalars.allSatisfy({ allowedChars.contains($0) }) else {
            return false
        }
        let digitsOnly = trimmed.filter { $0.isNumber }
        guard digitsOnly.count == 11 else { return false }
        return (trimmed.hasPrefix("+7") && digitsOnly.hasPrefix("7")) ||
               (trimmed.hasPrefix("8") && digitsOnly.hasPrefix("8"))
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
        return defaults.string(forKey: loginKey) != nil && defaults.string(forKey: passwordKey) != nil
    }
    
    func saveCredentials(login: String, password: String) {
        defaults.set(login, forKey: loginKey)
        defaults.set(password, forKey: passwordKey)
    }
    
    func validateCredentials(login: String, password: String) -> Bool {
        let savedLogin = defaults.string(forKey: loginKey)
        let savedPassword = defaults.string(forKey: passwordKey)
        return savedLogin == login && savedPassword == password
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

final class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    func fetchProducts(urlString: String, completion: @escaping (Result<[Product], Error>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let data = data else {
                DispatchQueue.main.async { completion(.failure(URLError(.badServerResponse))) }
                return
            }
            do {
                let products = try JSONDecoder().decode([Product].self, from: data)
                DispatchQueue.main.async { completion(.success(products)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }
}
