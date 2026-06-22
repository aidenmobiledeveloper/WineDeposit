import Foundation
import SwiftData

@MainActor
final class RecordListViewModel: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var records: [WineRecord] = []
    @Published var errorMessage: String?

    func load(context: ModelContext) {
        do {
            let term = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            var descriptor = FetchDescriptor<WineRecord>(
                sortBy: [SortDescriptor(\.date, order: .reverse)]
            )

            if !term.isEmpty {
                descriptor.predicate = #Predicate<WineRecord> { record in
                    record.customerName.localizedStandardContains(term)
                        || record.itemName.localizedStandardContains(term)
                }
            }
            records = try context.fetch(descriptor)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func redeem(
        _ record: WineRecord,
        employee: Employee,
        context: ModelContext
    ) throws {
        guard record.redeemedAt == nil else { return }
        record.redeemedAt = .now
        record.redeemedByEmployeeID = employee.id
        record.redeemedByName = employee.name
        try context.save()
        load(context: context)
    }

    func delete(_ record: WineRecord, context: ModelContext) throws {
        context.delete(record)
        try context.save()
        load(context: context)
    }
}
