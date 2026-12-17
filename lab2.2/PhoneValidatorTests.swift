import XCTest
@testable import ProductsApp // Замените на имя вашего таргета в Xcode

final class PhoneValidatorTests: XCTestCase {
    
    func testValidRussianPhones() {
        XCTAssertTrue(PhoneValidator.isValidRussianPhone("+79991234567"))
        XCTAssertTrue(PhoneValidator.isValidRussianPhone("89991234567"))
        XCTAssertTrue(PhoneValidator.isValidRussianPhone("+7 (999) 123-45-67"))
        XCTAssertTrue(PhoneValidator.isValidRussianPhone("8 (916) 000-11-22"))
    }
    
    func testInvalidCountryCode() {
        XCTAssertFalse(PhoneValidator.isValidRussianPhone("+19991234567"))
        XCTAssertFalse(PhoneValidator.isValidRussianPhone("+375291234567"))
        XCTAssertFalse(PhoneValidator.isValidRussianPhone("79991234567"))
    }
    
    func testInvalidLengthAndCharacters() {
        XCTAssertFalse(PhoneValidator.isValidRussianPhone(""))
        XCTAssertFalse(PhoneValidator.isValidRussianPhone("+7999123456"))
        XCTAssertFalse(PhoneValidator.isValidRussianPhone("+799912345678"))
        XCTAssertFalse(PhoneValidator.isValidRussianPhone("+7999abc4567"))
    }
}
