import Foundation
import SwiftData

@Model
final class WineRecord {
    var id: UUID = UUID()
    var date: Date = Date()
    var customerName: String = ""
    var itemName: String = ""
    var quantity: Int = 1
    var signatureData: Data?
    var handler: Employee?
    var createdAt: Date = Date()

    // 核銷欄位保留當下員工快照，避免員工被刪除後遺失稽核資訊。
    var redeemedAt: Date?
    var redeemedByEmployeeID: String?
    var redeemedByName: String?

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        customerName: String,
        itemName: String,
        quantity: Int,
        signatureData: Data? = nil,
        handler: Employee? = nil
    ) {
        self.id = id
        self.date = date
        self.customerName = customerName
        self.itemName = itemName
        self.quantity = quantity
        self.signatureData = signatureData
        self.handler = handler
    }

    var isRedeemed: Bool {
        redeemedAt != nil
    }

    var expiryDate: Date {
        ExpirationRuleEngine.expiryDate(for: itemName, depositDate: date)
    }

    var isExpired: Bool {
        ExpirationRuleEngine.isExpired(itemName: itemName, depositDate: date)
    }

    var isExpiringSoon: Bool {
        ExpirationRuleEngine.isExpiringSoon(itemName: itemName, depositDate: date)
    }
}
