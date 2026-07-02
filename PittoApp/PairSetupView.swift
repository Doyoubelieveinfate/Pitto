import SwiftData
import SwiftUI

struct PairSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasPair") private var hasPair = false
    @AppStorage("partnerName") private var partnerName = "たいせつな人"
    @AppStorage("partnerEmoji") private var partnerEmoji = "💞"

    @State private var displayName = "Pittoユーザー"
    @State private var emoji = "🫶"
    @State private var inviteURL: URL?
    @State private var pastedInvite = ""
    @State private var isCreatingInvite = false
    @State private var errorText: String?
    @State private var showingScanner = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SectionHeader(
                        title: "ペア設定",
                        subtitle: "v1は1ユーザー1ペアです。招待リンクかQRで相手に参加してもらいます。"
                    )

                    PittoCard {
                        VStack(alignment: .leading, spacing: 12) {
                            TextField("あなたの表示名", text: $displayName)
                                .textFieldStyle(.roundedBorder)
                            TextField("絵文字", text: $emoji)
                                .textFieldStyle(.roundedBorder)
                            PittoPrimaryButton(
                                title: isCreatingInvite ? "作成中" : "招待リンクを作る",
                                systemImage: "link",
                                isDisabled: isCreatingInvite
                            ) {
                                createInvite()
                            }
                            .accessibilityIdentifier("pair.createInvite")
                        }
                    }

                    if let inviteURL {
                        inviteCard(inviteURL)
                    }

                    PittoCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("招待を受ける")
                                .font(.headline)
                            TextField("CKShare URLを貼り付け", text: $pastedInvite)
                                .textFieldStyle(.roundedBorder)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.URL)
                            HStack {
                                Button {
                                    showingScanner = true
                                } label: {
                                    Label("QRを読み取る", systemImage: "qrcode.viewfinder")
                                }
                                .buttonStyle(.bordered)

                                Button("この端末で承諾済みにする") {
                                    markPairedFromInvite()
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(PittoTheme.peach)
                                .disabled(pastedInvite.isEmpty)
                            }
                        }
                    }

                    if let errorText {
                        Text(errorText)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
                .padding()
            }
            .navigationTitle("ペア")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .sheet(isPresented: $showingScanner) {
                QRScannerView { code in
                    pastedInvite = code
                }
            }
        }
    }

    private func inviteCard(_ url: URL) -> some View {
        PittoCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("招待リンク")
                    .font(.headline)
                Image(uiImage: QRCodeFactory.makeImage(from: url.absoluteString))
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 220)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("招待QRコード")
                ShareLink(item: url) {
                    Label("LINEなどで共有", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(PittoTheme.peach)
                Text(url.absoluteString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
        }
    }

    private func createInvite() {
        isCreatingInvite = true
        errorText = nil
        Task {
            do {
                let url = try await CloudPairService.shared.createInvite(displayName: displayName, emoji: emoji)
                await MainActor.run {
                    inviteURL = url
                    partnerName = "承諾待ち"
                    partnerEmoji = "💌"
                    let record = PairRecord(partnerName: partnerName, partnerEmoji: partnerEmoji, shareURLString: url.absoluteString)
                    modelContext.insert(record)
                    try? modelContext.save()
                    isCreatingInvite = false
                }
            } catch {
                await MainActor.run {
                    #if targetEnvironment(simulator)
                    inviteURL = URL(string: "https://www.icloud.com/share/pitto-demo-\(UUID().uuidString)")!
                    errorText = "iCloud招待は未設定のためデモリンクを表示しています。App Store提出前にCloudKit containerを登録してください。"
                    #else
                    errorText = "iCloud招待を作成できませんでした。iCloudログインとCloudKit設定を確認してください。"
                    #endif
                    isCreatingInvite = false
                }
            }
        }
    }

    private func markPairedFromInvite() {
        hasPair = true
        partnerName = "ペア"
        partnerEmoji = "💞"
        let record = PairRecord(partnerName: partnerName, partnerEmoji: partnerEmoji, shareURLString: pastedInvite, pairedAt: .now)
        modelContext.insert(record)
        try? modelContext.save()
        dismiss()
    }
}
