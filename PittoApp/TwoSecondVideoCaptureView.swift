import AVFoundation
import SwiftData
import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct TwoSecondVideoCaptureView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(AppState.self) private var appState
    @AppStorage("activePlan") private var activePlanRaw = PittoPlan.free.rawValue
    @AppStorage("partnerName") private var partnerName = "たいせつな人"

    @State private var showingPicker = false
    @State private var caption = ""
    @State private var selectedVideoURL: URL?
    @State private var posterImage = UIImage(named: "SamplePairPhoto") ?? UIImage()

    private var isPlus: Bool {
        (PittoPlan(rawValue: activePlanRaw) ?? .free).isPlus
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(
                    title: "2秒動画",
                    subtitle: "Plus限定。2秒以内・2MB以下の短い動画をホーム画面の思い出として送れます。"
                )

                Image(uiImage: posterImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(alignment: .center) {
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 58))
                            .foregroundStyle(.white)
                            .shadow(radius: 6)
                    }

                TextField("動画にひとこと", text: $caption)
                    .textFieldStyle(.roundedBorder)

                Button {
                    showingPicker = true
                } label: {
                    Label("2秒動画を撮る/選ぶ", systemImage: "video.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(!isPlus)

                PittoPrimaryButton(title: "動画を送信", systemImage: "paperplane.fill", isDisabled: selectedVideoURL == nil || !isPlus) {
                    sendVideo()
                }

                if !isPlus {
                    Text("2秒動画はPlus限定です。Plus登録後に使えます。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }
            .padding()
            .pittoScreenBackground()
            .navigationTitle("2秒動画")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
            .sheet(isPresented: $showingPicker) {
                VideoPicker { url, poster in
                    selectedVideoURL = url
                    posterImage = poster
                }
            }
        }
    }

    private func sendVideo() {
        guard let selectedVideoURL else { return }
        do {
            _ = try PhotoStore.saveVideo(
                sourceURL: selectedVideoURL,
                posterImage: posterImage,
                caption: caption,
                senderName: "あなた",
                senderEmoji: "🫶",
                context: modelContext
            )
            NotificationCoordinator.schedulePhotoDelivered(partnerName: partnerName)
            appState.toast = "2秒動画を送りました"
            dismiss()
        } catch {
            appState.toast = "動画保存に失敗しました"
        }
    }
}

struct VideoPicker: UIViewControllerRepresentable {
    var onVideo: (URL, UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.mediaTypes = [UTType.movie.identifier]
        picker.videoMaximumDuration = VideoPolicy.maximumDurationSeconds
        picker.videoQuality = .typeMedium
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onVideo: onVideo)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        var onVideo: (URL, UIImage) -> Void

        init(onVideo: @escaping (URL, UIImage) -> Void) {
            self.onVideo = onVideo
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let url = info[.mediaURL] as? URL {
                onVideo(url, posterImage(for: url))
            }
            picker.dismiss(animated: true)
        }

        private func posterImage(for url: URL) -> UIImage {
            let asset = AVAsset(url: url)
            let generator = AVAssetImageGenerator(asset: asset)
            generator.appliesPreferredTrackTransform = true
            if let cgImage = try? generator.copyCGImage(at: .zero, actualTime: nil) {
                return UIImage(cgImage: cgImage)
            }
            return UIImage(named: "SamplePairPhoto") ?? UIImage()
        }
    }
}

