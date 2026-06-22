import SwiftData
import SwiftUI

@main
struct WineDepositApp: App {
    @StateObject private var session = SessionStore()

    private let modelContainer: ModelContainer = {
        let schema = Schema([
            Employee.self,
            WineRecord.self
        ])

        do {
            let applicationSupportURL = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let storeURL = applicationSupportURL.appending(
                path: "WineDeposit.store",
                directoryHint: .notDirectory
            )

            #if DEBUG
            let configuration = ModelConfiguration(
                "WineDeposit",
                schema: schema,
                url: storeURL,
                cloudKitDatabase: .none
            )
            #else
            let configuration = ModelConfiguration(
                "WineDeposit",
                schema: schema,
                url: storeURL,
                cloudKitDatabase: .automatic
            )
            #endif

            return try ModelContainer(
                for: schema,
                configurations: [configuration]
            )
        } catch {
            fatalError("無法建立 SwiftData 容器：\(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
        }
        .modelContainer(modelContainer)
    }
}
