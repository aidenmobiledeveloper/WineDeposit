import XCTest
@testable import WineDeposit

final class OCRParserTests: XCTestCase {
    func testParsesLabeledTraditionalChineseFields() {
        let result = OCRParser.parse(
            lines: ["客戶姓名：王小明", "酒品項：法國紅酒"],
            confidence: 0.93
        )

        XCTAssertEqual(result.customerName, "王小明")
        XCTAssertEqual(result.itemName, "法國紅酒")
        XCTAssertFalse(result.needsManualReview)
    }

    func testLowConfidenceRequiresReview() {
        let result = OCRParser.parse(
            lines: ["客戶：陳小姐", "品項：威士忌"],
            confidence: 0.61
        )
        XCTAssertTrue(result.needsManualReview)
    }

    func testUnavailableConfidenceRequiresReview() {
        let result = OCRParser.parse(
            lines: ["客戶：陳小姐", "品項：威士忌"],
            confidence: nil
        )
        XCTAssertTrue(result.needsManualReview)
    }
}
