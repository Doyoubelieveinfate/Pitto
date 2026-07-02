import AVFoundation
import CloudKit
import SwiftUI
import UserNotifications

struct OnboardingView: View {
    var onComplete: () -> Void

    @State private var page = 0
    @State private var cameraAllowed = false
    @State private var notificationAllowed = false
    @State private var iCloudStatusText = "確認中"

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                valuePage
                    .tag(0)
                permissionPage
                    .tag(1)
                readyPage
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            HStack {
                Button(page == 0 ? "あとで" : "戻る") {
                    if page == 0 {
                        onComplete()
                    } else {
                        withAnimation { page -= 1 }
                    }
                }
                .buttonStyle(.borderless)

                Spacer()

                Button(page == 2 ? "はじめる" : "続ける") {
                    if page == 2 {
                        onComplete()
                    } else {
                        withAnimation { page += 1 }
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(PittoTheme.peach)
                .accessibilityIdentifier("onboarding.next")
            }
            .padding()
        }
        .pittoScreenBackground()
        .task {
            await loadICloudStatus()
        }
    }

    private var valuePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Image("OnboardingHero")
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .shadow(radius: 16, y: 10)

                VStack(alignment: .leading, spacing: 12) {
                    Text("LINEを開かなくても、ホーム画面にあの子がいる。")
                        .font(.largeTitle.weight(.bold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("撮った写真を1:1のペアにだけ届ける、カップルと親友のための写真ウィジェットです。")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 10) {
                    Label("3タップ送信", systemImage: "camera.aperture")
                    Label("ペア専用", systemImage: "heart.fill")
                    Label("Widget反応", systemImage: "rectangle.on.rectangle.angled")
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(PittoTheme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .padding()
        }
    }

    private var permissionPage: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(
                title: "最初に必要な許可",
                subtitle: "許可は使う直前に確認します。iCloudはペア招待と写真同期に使います。"
            )

            permissionRow(
                title: "カメラ",
                subtitle: cameraAllowed ? "許可済み" : "写真を撮るために必要です",
                systemImage: "camera.fill"
            ) {
                Task {
                    cameraAllowed = await AVCaptureDevice.requestAccess(for: .video)
                }
            }

            permissionRow(
                title: "通知",
                subtitle: notificationAllowed ? "許可済み" : "写真・おねだり・リアクションを知らせます",
                systemImage: "bell.badge.fill"
            ) {
                Task {
                    notificationAllowed = await NotificationCoordinator.requestAuthorizationIfNeeded()
                }
            }

            PittoCard {
                HStack(spacing: 12) {
                    Image(systemName: "icloud.fill")
                        .font(.title2)
                        .foregroundStyle(PittoTheme.mint)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("iCloud")
                            .font(.headline)
                        Text(iCloudStatusText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            Spacer()
        }
        .padding()
    }

    private var readyPage: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "heart.rectangle.fill")
                .font(.system(size: 92))
                .foregroundStyle(PittoTheme.peach, PittoTheme.mint)
                .symbolRenderingMode(.palette)
                .accessibilityHidden(true)
            VStack(spacing: 10) {
                Text("ペアを招待したら準備完了")
                    .font(.largeTitle.weight(.bold))
                    .multilineTextAlignment(.center)
                Text("あとから設定でプロフィール、記念日、着せ替え、通知を変更できます。")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            Spacer()
        }
        .padding()
    }

    private func permissionRow(title: String, subtitle: String, systemImage: String, action: @escaping () -> Void) -> some View {
        PittoCard {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(PittoTheme.peach)
                    .frame(width: 32)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("許可") {
                    action()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private func loadICloudStatus() async {
        let status = await CloudPairService.shared.accountStatus()
        await MainActor.run {
            switch status {
            case .available:
                iCloudStatusText = "利用可能です"
            case .noAccount:
                iCloudStatusText = "iCloudにログインするとペア招待を使えます"
            case .restricted:
                iCloudStatusText = "制限されています。設定を確認してください"
            case .couldNotDetermine:
                iCloudStatusText = "確認できませんでした。あとで再試行できます"
            case .temporarilyUnavailable:
                iCloudStatusText = "一時的に利用できません"
            @unknown default:
                iCloudStatusText = "状態を確認できませんでした"
            }
        }
    }
}
