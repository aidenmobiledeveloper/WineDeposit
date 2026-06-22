import Foundation

enum ExpirationRuleEngine {
    // 由較具體的關鍵字往一般項目排列，找不到時採 90 天。
    static let rules: [(keyword: String, days: Int)] = [
        ("香檳", 14),
        ("氣泡酒", 14),
        ("白酒", 21),
        ("紅酒", 30),
        ("清酒", 30),
        ("燒酎", 90),
        ("威士忌", 180),
        ("白蘭地", 180),
        ("琴酒", 180),
        ("伏特加", 180),
        ("啤酒", 7)
    ]

    static let defaultDays = 90

    static var selectableItems: [String] {
        rules.map(\.keyword) + ["其他"]
    }

    static func storageDays(for itemName: String) -> Int {
        let normalized = itemName.folding(
            options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive],
            locale: .current
        )

        return rules.first { normalized.localizedStandardContains($0.keyword) }?.days
            ?? defaultDays
    }

    static func expiryDate(
        for itemName: String,
        depositDate: Date,
        calendar: Calendar = .current
    ) -> Date {
        calendar.date(
            byAdding: .day,
            value: storageDays(for: itemName),
            to: depositDate
        ) ?? depositDate
    }

    static func isExpired(
        itemName: String,
        depositDate: Date,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Bool {
        expiryDate(for: itemName, depositDate: depositDate, calendar: calendar) <= now
    }

    static func isExpiringSoon(
        itemName: String,
        depositDate: Date,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Bool {
        let expiry = expiryDate(for: itemName, depositDate: depositDate, calendar: calendar)
        guard expiry > now,
              let sevenDaysLater = calendar.date(byAdding: .day, value: 7, to: now) else {
            return false
        }
        return expiry <= sevenDaysLater
    }
}
