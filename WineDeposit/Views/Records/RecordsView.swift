import SwiftData
import SwiftUI

struct RecordsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel = RecordListViewModel()

    @State private var showsAddRecord = false
    @State private var deleteCandidate: WineRecord?
    @State private var authorizationCandidate: WineRecord?
    @State private var errorMessage: String?

    var body: some View {
        List {
            ForEach(viewModel.records) { record in
                NavigationLink {
                    RecordDetailView(record: record)
                } label: {
                    RecordRow(record: record)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        deleteCandidate = record
                    } label: {
                        Label("刪除", systemImage: "trash")
                    }
                }
            }
        }
        .overlay {
            if viewModel.records.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
            }
        }
        .navigationTitle("寄酒紀錄")
        .searchable(text: $viewModel.searchText, prompt: "搜尋客戶姓名或酒品項")
        .onChange(of: viewModel.searchText) { _, _ in
            viewModel.load(context: modelContext)
        }
        .task {
            viewModel.load(context: modelContext)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showsAddRecord = true
                } label: {
                    Label("新增寄酒", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showsAddRecord, onDismiss: {
            viewModel.load(context: modelContext)
        }) {
            AddRecordView()
        }
        .sheet(item: $authorizationCandidate) { record in
            ManagerAuthenticationView(
                reason: "刪除寄酒紀錄需要店長授權"
            ) {
                do {
                    try viewModel.delete(record, context: modelContext)
                } catch {
                    errorMessage = error.localizedDescription
                }
            }
        }
        .confirmationDialog(
            "確定刪除這筆寄酒紀錄？",
            isPresented: Binding(
                get: { deleteCandidate != nil },
                set: { if !$0 { deleteCandidate = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("刪除", role: .destructive) {
                authorizationCandidate = deleteCandidate
                deleteCandidate = nil
            }
            Button("取消", role: .cancel) {
                deleteCandidate = nil
            }
        } message: {
            Text("刪除後無法復原，下一步將要求店長驗證。")
        }
        .alert("操作失敗", isPresented: .constant(errorMessage != nil)) {
            Button("好") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }
}

struct RecordRow: View {
    let record: WineRecord

    var body: some View {
        HStack(spacing: 14) {
            VStack {
                Text(record.quantity, format: .number)
                    .font(.title3.bold())
                Text("瓶").font(.caption).foregroundStyle(.secondary)
            }
            .frame(width: 48, height: 52)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(record.customerName).font(.headline)
                    if record.isExpired && !record.isRedeemed {
                        StatusBadge(text: "已過期", color: .red)
                    } else if record.isExpiringSoon && !record.isRedeemed {
                        StatusBadge(text: "即將到期", color: .orange)
                    } else if record.isRedeemed {
                        StatusBadge(text: "已核銷", color: .secondary)
                    }
                }
                Text(record.itemName)
                Text("寄酒 \(record.date.formatted(date: .abbreviated, time: .omitted)) · 到期 \(record.expiryDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 5)
    }
}
