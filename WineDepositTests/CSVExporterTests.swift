import XCTest
@testable import WineDeposit

final class CSVExporterTests: XCTestCase {
    func testEscapesCommaAndQuote() {
        let employee = Employee(
            id: "E001",
            name: "店長",
            passwordHash: PasswordHasher.hash("1234"),
            role: .manager
        )
        let record = WineRecord(
            customerName: "王先生, VIP",
            itemName: "酒莊「精選」\"紅酒",
            quantity: 2,
            handler: employee
        )

        let csv = CSVExporter.csv(records: [record])
        XCTAssertTrue(csv.contains("\"王先生, VIP\""))
        XCTAssertTrue(csv.contains("\"酒莊「精選」\"\"紅酒\""))
        XCTAssertTrue(csv.contains("E001"))
    }
}
