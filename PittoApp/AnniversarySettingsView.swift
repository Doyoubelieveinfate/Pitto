import SwiftUI

struct AnniversarySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("anniversaryDateTimeInterval") private var anniversaryDateTimeInterval = Date().timeIntervalSince1970
    @AppStorage("anniversaryEnabled") private var anniversaryEnabled = false

    private var anniversaryDate: Binding<Date> {
        Binding {
            Date(timeIntervalSince1970: anniversaryDateTimeInterval)
        } set: { newValue in
            anniversaryDateTimeInterval = newValue.timeIntervalSince1970
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("記念日") {
                    Toggle("ウィジェットに日数を表示", isOn: $anniversaryEnabled)
                    DatePicker("開始日", selection: anniversaryDate, displayedComponents: .date)
                    if anniversaryEnabled, let text = AnniversaryFormatter.currentText() {
                        Text(text)
                            .font(.headline)
                            .foregroundStyle(PittoTheme.peach)
                    }
                }

                Section {
                    Text("交際開始日、親友記念日、遠距離開始日などを登録できます。ロック画面Widgetでは軽量テキストとして表示します。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("記念日")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") { dismiss() }
                }
            }
        }
    }
}
