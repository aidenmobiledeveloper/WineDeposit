import SwiftUI

struct WineItemPicker: View {
    @Binding var selection: String
    var needsReview = false

    private var choices: [String] {
        let current = selection.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !current.isEmpty,
              !ExpirationRuleEngine.selectableItems.contains(current) else {
            return ExpirationRuleEngine.selectableItems
        }
        return [current] + ExpirationRuleEngine.selectableItems
    }

    var body: some View {
        Picker(selection: $selection) {
            Text("請選擇").tag("")
            ForEach(choices, id: \.self) { item in
                Text(item).tag(item)
            }
        } label: {
            HStack(spacing: 6) {
                Text("酒品項")
                if needsReview {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .accessibilityLabel("需要人工確認")
                }
            }
        }
    }
}
