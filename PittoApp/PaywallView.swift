import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    private let isScreenshotMode = ProcessInfo.processInfo.arguments.contains("-ScreenshotPaywall")

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SectionHeader(
                        title: "Pitto Plus",
                        subtitle: "ふたりの履歴、着せ替え、高画質、既読、カスタムリアクションを解放します。"
                    )

                    comparisonTable

                    if isScreenshotMode {
                        fallbackPricingCards
                    } else {
                        SubscriptionStoreView(productIDs: PittoPlan.plusProductIDs)
                            .subscriptionStoreButtonLabel(.multiline)
                            .subscriptionStorePickerItemBackground(.thinMaterial)
                            .frame(minHeight: 320)
                            .accessibilityIdentifier("paywall.subscriptionStore")
                    }

                    PittoCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("クリエイター用オファーコード")
                                .font(.headline)
                            Text("StoreKitのオファーコードはApp Store Connectで発行します。コードを持っている人はここから入力できます。")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Button {
                                SKPaymentQueue.default().presentCodeRedemptionSheet()
                            } label: {
                                Label("オファーコードを入力", systemImage: "ticket")
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
                .padding()
            }
            .pittoScreenBackground()
            .navigationTitle("Plus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("復元") {
                        Task { await PurchaseService.shared.refreshEntitlements() }
                    }
                }
            }
        }
    }

    private var fallbackPricingCards: some View {
        VStack(spacing: 12) {
            planCard(plan: .plusMonthly, caption: "毎月更新。いつでも解約できます")
            planCard(plan: .plusYearly, caption: "月額よりお得な年額プラン")
        }
        .accessibilityIdentifier("paywall.fallbackPricing")
    }

    private func planCard(plan: PittoPlan, caption: String) -> some View {
        PittoCard {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(plan.shortTitle)
                        .font(.headline)
                    Text(caption)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text(plan.fallbackPriceText)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(PittoTheme.peach)
            }
        }
    }

    private var comparisonTable: some View {
        PittoCard {
            VStack(spacing: 12) {
                featureRow("送信", free: "無制限", plus: "無制限")
                featureRow("履歴", free: "30日/100枚", plus: "無制限")
                featureRow("着せ替え", free: "基本", plus: "全解放")
                featureRow("広告", free: "あり", plus: "なし")
                featureRow("高画質/動画", free: "標準", plus: "高画質/2秒動画")
                featureRow("リアクション", free: "6種", plus: "カスタム")
            }
        }
    }

    private func featureRow(_ title: String, free: String, plus: String) -> some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(free)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 84)
            Text(plus)
                .font(.caption.weight(.semibold))
                .foregroundStyle(PittoTheme.peach)
                .frame(width: 100)
        }
    }
}
