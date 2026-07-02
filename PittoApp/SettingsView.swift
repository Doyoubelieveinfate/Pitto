import AppTrackingTransparency
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PittoPhoto.createdAt, order: .reverse) private var photos: [PittoPhoto]

    @AppStorage("profileName") private var profileName = "あなた"
    @AppStorage("profileEmoji") private var profileEmoji = "🫶"
    @AppStorage("moodEmoji") private var moodEmoji = "☺️"
    @AppStorage("hasPair") private var hasPair = false
    @AppStorage("partnerName") private var partnerName = "たいせつな人"
    @AppStorage("partnerEmoji") private var partnerEmoji = "💞"
    @AppStorage("activePlan") private var activePlanRaw = PittoPlan.free.rawValue
    @AppStorage("notificationsEnabled") private var notificationsEnabled = false
    @AppStorage("trackingPromptShown") private var trackingPromptShown = false

    @State private var showingDeleteConfirmation = false

    private var activePlan: PittoPlan {
        PittoPlan(rawValue: activePlanRaw) ?? .free
    }

    var body: some View {
        Form {
            Section("プロフィール") {
                TextField("名前", text: $profileName)
                TextField("絵文字", text: $profileEmoji)
                TextField("機嫌ステータス", text: $moodEmoji)
                HStack {
                    Text("現在のプラン")
                    Spacer()
                    Text(activePlan.fallbackPriceText)
                        .foregroundStyle(.secondary)
                }
            }

            Section("ペア管理") {
                HStack {
                    Text(partnerEmoji)
                    Text(hasPair ? partnerName : "未設定")
                    Spacer()
                    Button(hasPair ? "再招待" : "招待") {
                        appState.showingPairSetup = true
                    }
                }

                Button("ペアを解除", role: .destructive) {
                    hasPair = false
                    partnerName = "たいせつな人"
                    partnerEmoji = "💞"
                }
                .disabled(!hasPair)

                Button("ブロックしてウィジェットを消す", role: .destructive) {
                    hasPair = false
                    try? SharedWidgetStore.writeSnapshot(.placeholder)
                }
                .disabled(!hasPair)

                Button("グループ管理") {
                    appState.showingGroupManagement = true
                }
            }

            Section("Plus") {
                Button("ペイウォールを表示") {
                    appState.showingPaywall = true
                }
                Button("購入を復元") {
                    Task { await PurchaseService.shared.refreshEntitlements() }
                }
                Link("サブスクリプション管理", destination: URL(string: "https://apps.apple.com/account/subscriptions")!)
            }

            Section("体験") {
                Button("着せ替えギャラリー") {
                    appState.showingThemeGallery = true
                }
                Button("記念日を設定") {
                    appState.showingAnniversarySettings = true
                }
                Button("ふたりレポを作成") {
                    appState.showingMonthlyReport = true
                }
                Button("2秒動画") {
                    appState.showingVideoCapture = true
                }
                Toggle("通知", isOn: $notificationsEnabled)
                    .onChange(of: notificationsEnabled) { _, newValue in
                        if newValue {
                            Task {
                                notificationsEnabled = await NotificationCoordinator.requestAuthorizationIfNeeded()
                            }
                        }
                    }
                Button("広告のトラッキング許可を確認") {
                    requestTrackingIfNeeded()
                }
                .disabled(trackingPromptShown)
            }

            Section("安全と審査対応") {
                Button("問題を通報") {
                    appState.toast = "通報を記録しました。24時間以内の対応ポリシー対象です。"
                }
                Link("利用規約", destination: PittoConstants.termsURL)
                Link("プライバシーポリシー", destination: PittoConstants.privacyURL)
                Link("サポート", destination: PittoConstants.supportURL)
                Button("アカウントと全データを削除", role: .destructive) {
                    showingDeleteConfirmation = true
                }
            }
        }
        .navigationTitle("設定")
        .confirmationDialog("全データを削除しますか？", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button("削除する", role: .destructive) {
                deleteAccountData()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("端末内データを削除し、CloudKit側の削除は次回同期キューで処理します。")
        }
    }

    private func requestTrackingIfNeeded() {
        trackingPromptShown = true
        ATTrackingManager.requestTrackingAuthorization { _ in }
    }

    private func deleteAccountData() {
        try? PhotoStore.deleteAll(photos: photos, context: modelContext)
        hasPair = false
        partnerName = "たいせつな人"
        partnerEmoji = "💞"
        appState.toast = "端末内データを削除しました"
    }
}
