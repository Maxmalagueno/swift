import Foundation

enum ProfileValidator {
    static func isValidRussianPhone(_ phone: String) -> Bool {
        let digits = phone.filter(\.isNumber)
        return digits.count == 11 && (digits.first == "7" || digits.first == "8")
    }
}
