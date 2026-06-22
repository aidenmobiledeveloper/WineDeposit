import Foundation
import SwiftData

@MainActor
final class AddRecordViewModel: ObservableObject {
    @Published var date = Date()
    @Published var customerName = ""
    @Published var itemName = ""
    @Published var quantity = 1
    @Published var signatureData: Data?
    @Published var needsCustomerReview = false
    @Published var needsItemReview = false
    @Published var alertMessage: String?

    var canSave: Bool {
        !customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !itemName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && quantity > 0
            && signatureData != nil
    }

    func apply(scanResult: OCRScanResult) {
        if let customerName = scanResult.customerName {
            self.customerName = customerName
        }
        if let itemName = scanResult.itemName {
            self.itemName = itemName
        }

        needsCustomerReview = scanResult.customerName?.isEmpty != false
            || scanResult.confidence == nil
            || (scanResult.confidence ?? 0) < 0.7
        needsItemReview = scanResult.itemName?.isEmpty != false
            || scanResult.confidence == nil
            || (scanResult.confidence ?? 0) < 0.7

        if scanResult.needsManualReview {
            alertMessage = "掃描結果信心值不足或欄位缺失，請人工確認標示欄位。"
        }
    }

    func save(context: ModelContext, employee: Employee) throws {
        guard canSave else {
            throw ValidationError.incompleteRecord
        }

        let record = WineRecord(
            date: date,
            customerName: customerName.trimmingCharacters(in: .whitespacesAndNewlines),
            itemName: itemName.trimmingCharacters(in: .whitespacesAndNewlines),
            quantity: quantity,
            signatureData: signatureData,
            handler: employee
        )
        context.insert(record)
        try context.save()
    }
}

enum ValidationError: LocalizedError {
    case incompleteRecord
    case invalidPIN
    case duplicateEmployeeID

    var errorDescription: String? {
        switch self {
        case .incompleteRecord: "請填妥所有欄位並完成簽名。"
        case .invalidPIN: "PIN 必須為 4 位數字。"
        case .duplicateEmployeeID: "員工編號已存在。"
        }
    }
}
