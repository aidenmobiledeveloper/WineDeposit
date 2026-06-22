import Foundation

struct OCRScanResult: Equatable {
    var customerName: String?
    var itemName: String?
    var confidence: Float?

    var needsManualReview: Bool {
        customerName?.isEmpty != false
            || itemName?.isEmpty != false
            || confidence == nil
            || (confidence ?? 0) < 0.7
    }
}

enum OCRParser {
    static func parse(lines: [String], confidence: Float? = nil) -> OCRScanResult {
        let cleaned = lines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let customer = value(
            in: cleaned,
            labels: ["客戶姓名", "客戶", "姓名", "customer"]
        )
        let item = value(
            in: cleaned,
            labels: ["酒品項", "品項", "酒名", "item", "wine"]
        )

        let unlabeled = cleaned.filter { line in
            !["客戶", "姓名", "品項", "酒名", "customer", "item", "wine"]
                .contains { line.localizedCaseInsensitiveContains($0) }
        }

        return OCRScanResult(
            customerName: customer ?? unlabeled.first,
            itemName: item ?? unlabeled.dropFirst().first,
            confidence: confidence
        )
    }

    private static func value(in lines: [String], labels: [String]) -> String? {
        for line in lines {
            for label in labels {
                guard let range = line.range(
                    of: label,
                    options: [.caseInsensitive, .diacriticInsensitive]
                ) else { continue }

                let suffix = line[range.upperBound...]
                    .trimmingCharacters(in: CharacterSet(charactersIn: " ：:-\t"))
                if !suffix.isEmpty {
                    return suffix
                }
            }
        }
        return nil
    }
}
