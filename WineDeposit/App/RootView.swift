import SwiftData
import SwiftUI

struct RootView: View {
    @Query private var employees: [Employee]

    var body: some View {
        Group {
            if employees.isEmpty {
                InitialSetupView()
            } else {
                MainSplitView()
            }
        }
        .animation(.snappy, value: employees.isEmpty)
    }
}

enum AppSection: String, CaseIterable, Identifiable {
    case dashboard
    case records
    case employees
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: "首頁"
        case .records: "寄酒紀錄"
        case .employees: "員工管理"
        case .settings: "設定與備份"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: "wineglass"
        case .records: "list.bullet.rectangle"
        case .employees: "person.2"
        case .settings: "gearshape"
        }
    }
}

struct MainSplitView: View {
    @State private var selection: AppSection? = .dashboard

    var body: some View {
        NavigationSplitView {
            List(AppSection.allCases, selection: $selection) { section in
                Label(section.title, systemImage: section.icon)
                    .tag(section)
            }
            .navigationTitle("寄酒管理")
        } detail: {
            switch selection ?? .dashboard {
            case .dashboard:
                DashboardView()
            case .records:
                RecordsView()
            case .employees:
                EmployeeManagementView()
            case .settings:
                SettingsView()
            }
        }
    }
}
