import SwiftData
import SwiftUI

struct DashboardView: View {
    @Query(sort: \WineRecord.date, order: .reverse) private var records: [WineRecord]
    @State private var showsAddRecord = false

    private var activeRecords: [WineRecord] {
        records.filter { !$0.isRedeemed }
    }

    private var expiringSoon: [WineRecord] {
        activeRecords.filter(\.isExpiringSoon)
    }

    private var expired: [WineRecord] {
        activeRecords.filter(\.isExpired)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("寄酒總覽").font(.largeTitle.bold())
                        Text("今天是 \(Date.now.formatted(date: .long, time: .omitted))")
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button {
                        showsAddRecord = true
                    } label: {
                        Label("新增寄酒", systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 180))], spacing: 16) {
                    MetricCard(title: "未核銷", value: activeRecords.count, color: .blue, icon: "wineglass")
                    MetricCard(title: "7 天內到期", value: expiringSoon.count, color: .orange, icon: "clock.badge.exclamationmark")
                    MetricCard(title: "已過期", value: expired.count, color: .red, icon: "exclamationmark.triangle")
                }

                VStack(alignment: .leading, spacing: 12) {
                    Label("即將過期（7 天內）", systemImage: "clock")
                        .font(.title2.bold())

                    if expiringSoon.isEmpty {
                        ContentUnavailableView(
                            "目前沒有即將過期的寄酒",
                            systemImage: "checkmark.circle",
                            description: Text("狀態很乾淨，漂亮。")
                        )
                        .frame(minHeight: 220)
                    } else {
                        ForEach(expiringSoon) { record in
                            NavigationLink {
                                RecordDetailView(record: record)
                            } label: {
                                RecordRow(record: record)
                            }
                            .buttonStyle(.plain)
                            Divider()
                        }
                    }
                }
                .padding()
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
            }
            .padding()
        }
        .sheet(isPresented: $showsAddRecord) {
            AddRecordView()
        }
    }
}

private struct MetricCard: View {
    let title: String
    let value: Int
    let color: Color
    let icon: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 2) {
                Text(value, format: .number).font(.title.bold())
                Text(title).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
