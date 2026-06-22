import Foundation

enum CSVExporter {
    static let headers = [
        "紀錄ID", "寄酒日期", "客戶姓名", "酒品項", "數量",
        "經手員工編號", "經手員工", "到期日", "是否過期",
        "核銷時間", "核銷員工編號", "核銷員工"
    ]

    static func csv(records: [WineRecord], now: Date = .now) -> String {
        let formatter = ISO8601DateFormatter()
        let rows = records.map { record in
            [
                record.id.uuidString,
                formatter.string(from: record.date),
                record.customerName,
                record.itemName,
                String(record.quantity),
                record.handler?.id ?? "",
                record.handler?.name ?? "",
                formatter.string(from: record.expiryDate),
                ExpirationRuleEngine.isExpired(
                    itemName: record.itemName,
                    depositDate: record.date,
                    now: now
                ) ? "是" : "否",
                record.redeemedAt.map(formatter.string(from:)) ?? "",
                record.redeemedByEmployeeID ?? "",
                record.redeemedByName ?? ""
            ].map(escape).joined(separator: ",")
        }

        return ([headers.map(escape).joined(separator: ",")] + rows)
            .joined(separator: "\n")
    }

    static func export(records: [WineRecord]) throws -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let filename = "寄酒備份-\(formatter.string(from: .now)).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        // UTF-8 BOM 讓 Excel 正確辨識繁體中文。
        try ("\u{FEFF}" + csv(records: records)).write(
            to: url,
            atomically: true,
            encoding: .utf8
        )
        return url
    }

    private static func escape(_ value: String) -> String {
        guard value.contains(",") || value.contains("\"") || value.contains("\n") else {
            return value
        }
        return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
    }
}
