import XCTest
@testable import WineDeposit

final class PasswordHasherTests: XCTestCase {
    func testSHA256IsStable() {
        XCTAssertEqual(
            PasswordHasher.hash("1234"),
            "03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4"
        )
    }

    func testVerifyRejectsWrongPIN() {
        let hash = PasswordHasher.hash("2468")
        XCTAssertTrue(PasswordHasher.verify("2468", against: hash))
        XCTAssertFalse(PasswordHasher.verify("1357", against: hash))
    }
}
