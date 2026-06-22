import SwiftUI
import VisionKit

struct ScannerView: View {
    @Environment(\.dismiss) private var dismiss
    let onResult: (OCRScanResult) -> Void

    @State private var lines: [String] = []
    @State private var scannerError: String?

    var body: some View {
        NavigationStack {
            Group {
                if DataScannerViewController.isSupported,
                   DataScannerViewController.isAvailable {
                    DataScannerRepresentable(lines: $lines, errorMessage: $scannerError)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    ContentUnavailableView(
                        "此裝置無法使用文字掃描",
                        systemImage: "camera.fill",
                        description: Text("請確認相機權限，並使用支援 Live Text 的實體 iPhone 或 iPad。")
                    )
                }
            }
            .navigationTitle("掃描紙本")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("套用") {
                        // DataScanner 不公開 Vision 每段文字的 confidence；
                        // nil 會觸發人工確認，避免把不確定內容直接入庫。
                        onResult(OCRParser.parse(lines: lines, confidence: nil))
                        dismiss()
                    }
                    .disabled(lines.isEmpty)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !lines.isEmpty {
                    Text("已辨識 \(lines.count) 段文字，套用後請人工確認。")
                        .font(.caption)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(.bar)
                }
            }
            .alert(
                "掃描失敗",
                isPresented: Binding(
                    get: { scannerError != nil },
                    set: { if !$0 { scannerError = nil } }
                )
            ) {
                Button("好") { scannerError = nil }
            } message: {
                Text(scannerError ?? "")
            }
        }
    }
}

private struct DataScannerRepresentable: UIViewControllerRepresentable {
    @Binding var lines: [String]
    @Binding var errorMessage: String?

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [
                .text(languages: ["zh-Hant", "en-US"])
            ],
            qualityLevel: .accurate,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isPinchToZoomEnabled: true,
            isGuidanceEnabled: true,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        Task { @MainActor in
            do {
                try scanner.startScanning()
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        return scanner
    }

    func updateUIViewController(
        _ uiViewController: DataScannerViewController,
        context: Context
    ) {}

    static func dismantleUIViewController(
        _ uiViewController: DataScannerViewController,
        coordinator: Coordinator
    ) {
        uiViewController.stopScanning()
    }

    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var parent: DataScannerRepresentable

        init(parent: DataScannerRepresentable) {
            self.parent = parent
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            becameUnavailableWithError error: DataScannerViewController.ScanningUnavailable
        ) {
            parent.errorMessage = error.localizedDescription
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didAdd addedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {
            update(allItems)
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didUpdate updatedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {
            update(allItems)
        }

        func dataScanner(
            _ dataScanner: DataScannerViewController,
            didRemove removedItems: [RecognizedItem],
            allItems: [RecognizedItem]
        ) {
            update(allItems)
        }

        private func update(_ items: [RecognizedItem]) {
            parent.lines = items.compactMap { item in
                guard case .text(let text) = item else { return nil }
                return text.transcript
            }
        }
    }
}
