import PencilKit
import SwiftUI

struct SignaturePad: View {
    @Binding var signatureData: Data?
    @State private var resetToken = UUID()

    var body: some View {
        VStack(spacing: 10) {
            SignatureCanvas(resetToken: resetToken) { data in
                signatureData = data
            }
            .background(Color(uiColor: .systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.secondary.opacity(0.3))
            }

            HStack {
                Text(signatureData == nil ? "請使用手指或 Apple Pencil 簽名" : "已完成簽名")
                    .font(.caption)
                    .foregroundStyle(signatureData == nil ? Color.secondary : Color.green)
                Spacer()
                Button("清除") {
                    resetToken = UUID()
                    signatureData = nil
                }
                .buttonStyle(.borderless)
            }
        }
    }
}

private struct SignatureCanvas: UIViewRepresentable {
    let resetToken: UUID
    let onChange: (Data?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onChange: onChange)
    }

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.delegate = context.coordinator
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: .label, width: 3)
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        context.coordinator.resetToken = resetToken
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        if context.coordinator.resetToken != resetToken {
            context.coordinator.resetToken = resetToken
            canvas.drawing = PKDrawing()
        }
    }

    static func dismantleUIView(_ canvas: PKCanvasView, coordinator: Coordinator) {
        coordinator.cancelPendingUpdate()
        canvas.delegate = nil
        canvas.resignFirstResponder()
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let onChange: (Data?) -> Void
        var resetToken: UUID?
        private var pendingUpdate: DispatchWorkItem?

        init(onChange: @escaping (Data?) -> Void) {
            self.onChange = onChange
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            pendingUpdate?.cancel()

            let drawing = canvasView.drawing
            let bounds = canvasView.bounds
            let update = DispatchWorkItem { [weak self] in
                guard let self else { return }
                guard !drawing.strokes.isEmpty else {
                    self.onChange(nil)
                    return
                }
                let image = drawing.image(from: bounds, scale: 2)
                self.onChange(image.pngData())
            }
            pendingUpdate = update

            // PencilKit 可能在 SwiftUI 正在更新 UIView 時觸發 delegate。
            // 延後合併簽名資料，避免同步發布狀態造成未定義的觸控行為。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.12,
                execute: update
            )
        }

        func cancelPendingUpdate() {
            pendingUpdate?.cancel()
            pendingUpdate = nil
        }
    }
}
