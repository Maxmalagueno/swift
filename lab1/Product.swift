import Foundation

struct Product: Codable {
    let id: Int
    let title: String
    let price: Double
    let category: String
}

final class StorageManager {
    static let shared = StorageManager()
    private let defaults = UserDefaults.standard
    
    private let loginKey = "user_login"
    private let passwordKey = "user_password"
    private let sortKey = "is_sorted_ascending"
    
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
    
    func clearAllData() {
        defaults.removeObject(forKey: loginKey)
        defaults.removeObject(forKey: passwordKey)
        defaults.removeObject(forKey: sortKey)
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
