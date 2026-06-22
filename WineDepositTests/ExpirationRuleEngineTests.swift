import XCTest
@testable import WineDeposit

final class ExpirationRuleEngineTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func testRuleMatching() {
        XCTAssertEqual(ExpirationRuleEngine.storageDays(for: "法國紅酒"), 30)
        XCTAssertEqual(ExpirationRuleEngine.storageDays(for: "單一麥芽威士忌"), 180)
        XCTAssertEqual(ExpirationRuleEngine.storageDays(for: "特調酒"), 90)
    }

    func testSelectableItemsFollowExpirationRules() {
        XCTAssertEqual(
            ExpirationRuleEngine.selectableItems,
            ExpirationRuleEngine.rules.map(\.keyword) + ["其他"]
        )
    }

    func testExpiredAtBoundary() {
        let deposit = Date(timeIntervalSince1970: 0)
        let expiry = calendar.date(byAdding: .day, value: 30, to: deposit)!

        XCTAssertTrue(
            ExpirationRuleEngine.isExpired(
                itemName: "紅酒",
                depositDate: deposit,
                now: expiry,
                calendar: calendar
            )
        )
    }

    func testExpiringWithinSevenDays() {
        let now = Date(timeIntervalSince1970: 0)
        let deposit = calendar.date(byAdding: .day, value: -24, to: now)!

        XCTAssertTrue(
            ExpirationRuleEngine.isExpiringSoon(
                itemName: "紅酒",
                depositDate: deposit,
                now: now,
                calendar: calendar
            )
        )
    }
}
