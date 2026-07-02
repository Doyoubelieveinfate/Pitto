import AVFoundation
import SwiftData
import SwiftUI

struct CameraHomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PittoPhoto.createdAt, order: .reverse) private var photos: [PittoPhoto]

    @AppStorage("hasPair") private var hasPair = false
    @AppStorage("partnerName") private var partnerName = "まだペアがいません"
    @AppStorage("partnerEmoji") private var partnerEmoji = "💞"
    @AppStorage("moodEmoji") private var moodEmoji = "☺️"
    @AppStorage("activePlan") private var activePlanRaw = PittoPlan.free.rawValue

    @State private var showingCamera = false
    @State private var showingSendAnimation = false

    private var activePlan: PittoPlan {
        PittoPlan(rawValue: activePlanRaw) ?? .free
    }

    var body: some View {
        @Bindable var appState = appState

        ZStack {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    capturePanel
                    latestReceivedPanel
                    quickActions
                }
                .padding()
                .padding(.bottom, 48)
            }
            .pittoScreenBackground()

            if showingSendAnimation {
                SendAnimationView()
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .navigationTitle("Pitto")
        .sheet(isPresented: $showingCamera) {
            CameraPicker { image in
                appState.editorInput = EditablePhoto(image: image)
            }
        }
        .sheet(item: $appState.editorInput) { input in
            PhotoEditorView(image: input.image) { editedImage, caption in
                saveAndSend(image: editedImage, caption: caption)
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text(partnerEmoji)
                .font(.system(size: 44))
                .frame(width: 58, height: 58)
                .background(PittoTheme.cardBackground)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(hasPair ? "\(partnerName)に届く" : "ペアを招待しよう")
                    .font(.title2.weight(.bold))
                Text(hasPair ? "いまの気分 \(moodEmoji) / 撮って、少し書いて、ホーム画面へ。" : "招待リンクかQRでペアやグループを作れます。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    private var capturePanel: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [PittoTheme.peach.opacity(0.22), PittoTheme.mint.opacity(0.22)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 252, height: 252)

                if let latest = photos.first, let image = PhotoStore.loadImage(fileName: latest.imageFileName) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 224, height: 224)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white, lineWidth: 8))
                } else {
                    Image("SamplePairPhoto")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 224, height: 224)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(.white, lineWidth: 8))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("カメラプレビュー")

            HStack(spacing: 16) {
                Button {
                    appState.showingThemeGallery = true
                } label: {
                    Image(systemName: "paintpalette.fill")
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("着せ替え")

                Button {
                    openCameraOrSample()
                } label: {
                    ZStack {
                        Circle()
                            .fill(PittoTheme.peach)
                            .frame(width: 76, height: 76)
                        Circle()
                            .stroke(.white, lineWidth: 5)
                            .frame(width: 62, height: 62)
                    }
                }
                .accessibilityLabel("写真を撮る")
                .accessibilityIdentifier("camera.shutter")

                Button {
                    appState.showingPairSetup = true
                } label: {
                    Image(systemName: "person.2.fill")
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("ペア設定")

                Button {
                    appState.showingVideoCapture = true
                } label: {
                    Image(systemName: "video.fill")
                        .frame(width: 48, height: 48)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel("2秒動画")
            }
        }
        .padding(.vertical, 20)
    }

    private var latestReceivedPanel: some View {
        PittoCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label("最新の受信", systemImage: "rectangle.stack.fill")
                        .font(.headline)
                    Spacer()
                    Text(AnniversaryFormatter.currentText() ?? "記念日は未設定")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let latestIncoming = photos.first(where: { $0.isIncoming }),
                   let image = PhotoStore.loadImage(fileName: latestIncoming.imageFileName) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Text(latestIncoming.caption)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    Text("相手から写真が届くと、ここにもウィジェットにも表示されます。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var quickActions: some View {
        VStack(spacing: 12) {
            if !hasPair {
                PittoPrimaryButton(title: "招待リンクを作る", systemImage: "link") {
                    appState.showingPairSetup = true
                }
            }

            Button {
                sendNudge()
            } label: {
                Label("いまの送って", systemImage: "bell.badge")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(!hasPair || !NudgeRateLimiter.canSend(lastSentAt: appState.lastNudgeSentAt))
            .accessibilityIdentifier("camera.nudge")

            if let text = NudgeRateLimiter.remainingText(lastSentAt: appState.lastNudgeSentAt) {
                Text(text)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !activePlan.isPlus {
                Button {
                    appState.showingPaywall = true
                } label: {
                    Label("Plusで履歴無制限・着せ替え全解放", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(PittoTheme.mint)
            }

            Button {
                appState.showingMonthlyReport = true
            } label: {
                Label("今月のふたりレポ", systemImage: "chart.bar.doc.horizontal")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }

    private func openCameraOrSample() {
        if ProcessInfo.processInfo.arguments.contains("-UITestMockCamera") {
            let image = UIImage(named: "SamplePairPhoto") ?? UIImage()
            appState.editorInput = EditablePhoto(image: image)
        } else if UIImagePickerController.isSourceTypeAvailable(.camera) {
            showingCamera = true
        } else {
            let image = UIImage(named: "SamplePairPhoto") ?? UIImage()
            appState.editorInput = EditablePhoto(image: image)
        }
    }

    private func saveAndSend(image: UIImage, caption: String) {
        do {
            _ = try PhotoStore.save(
                image: image,
                caption: caption,
                senderName: "あなた",
                senderEmoji: "🫶",
                context: modelContext
            )
            showingSendAnimation = true
            NotificationCoordinator.schedulePhotoDelivered(partnerName: partnerName)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                showingSendAnimation = false
                appState.toast = "ホーム画面に届けました"
            }
        } catch {
            appState.toast = "保存に失敗しました"
        }
    }

    private func sendNudge() {
        appState.lastNudgeSentAt = .now
        NotificationCoordinator.scheduleNudge(partnerName: partnerName)
        appState.toast = "おねだりを送りました"
    }
}

struct SendAnimationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 70))
                .foregroundStyle(PittoTheme.peach)
                .padding(28)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
                .shadow(radius: 20)
                .offset(y: reduceMotion ? 0 : -120)
                .opacity(reduceMotion ? 1 : 0)
                .animation(.easeInOut(duration: 1.1), value: reduceMotion)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(0.18))
        .accessibilityLabel("送信中")
    }
}
