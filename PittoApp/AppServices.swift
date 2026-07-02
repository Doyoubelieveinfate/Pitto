import AppTrackingTransparency
import AVFoundation
import CloudKit
import CoreImage.CIFilterBuiltins
import Foundation
import StoreKit
import SwiftData
import SwiftUI
import UIKit
import UserNotifications
import WidgetKit

@MainActor
enum PhotoStore {
    static func save(
        image: UIImage,
        caption: String,
        senderName: String,
        senderEmoji: String,
        isIncoming: Bool = false,
        context: ModelContext
    ) throws -> PittoPhoto {
        let id = UUID()
        let fileName = "\(id.uuidString).jpg"
        let url = photoURL(fileName: fileName)
        try FileManager.default.createDirectory(at: photoDirectoryURL(), withIntermediateDirectories: true)

        guard let data = image.jpegData(compressionQuality: 0.82) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to: url, options: [.atomic])

        let widgetFileName = PittoConstants.latestWidgetImageName
        let widgetURL = SharedWidgetStore.widgetImageURL(fileName: widgetFileName)
        try? FileManager.default.createDirectory(at: widgetURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: widgetURL, options: [.atomic])

        let photo = PittoPhoto(
            id: id,
            imageFileName: fileName,
            widgetImageFileName: widgetFileName,
            caption: caption,
            senderName: senderName,
            senderEmoji: senderEmoji,
            createdAt: .now,
            isIncoming: isIncoming,
            isSynced: false
        )
        context.insert(photo)
        context.insert(PendingUpload(photoID: id))
        try context.save()

        let snapshot = PittoWidgetSnapshot(
            imageFileName: widgetFileName,
            senderEmoji: senderEmoji,
            senderName: senderName,
            moodEmoji: UserDefaults.standard.string(forKey: "moodEmoji") ?? "☺️",
            relativeTimeText: "たった今",
            frameName: UserDefaults.standard.string(forKey: "selectedFrameName") ?? "peach",
            anniversaryText: AnniversaryFormatter.currentText(),
            lastReaction: nil,
            updatedAt: .now
        )
        try? SharedWidgetStore.writeSnapshot(snapshot)
        WidgetCenter.shared.reloadAllTimelines()
        return photo
    }

    static func saveVideo(
        sourceURL: URL,
        posterImage: UIImage,
        caption: String,
        senderName: String,
        senderEmoji: String,
        context: ModelContext
    ) throws -> PittoPhoto {
        let id = UUID()
        let videoFileName = "\(id.uuidString).mov"
        let imageFileName = "\(id.uuidString)-poster.jpg"
        try FileManager.default.createDirectory(at: photoDirectoryURL(), withIntermediateDirectories: true)

        let videoURL = photoURL(fileName: videoFileName)
        if FileManager.default.fileExists(atPath: videoURL.path) {
            try FileManager.default.removeItem(at: videoURL)
        }
        try FileManager.default.copyItem(at: sourceURL, to: videoURL)

        guard let imageData = posterImage.jpegData(compressionQuality: 0.82) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try imageData.write(to: photoURL(fileName: imageFileName), options: [.atomic])

        let photo = PittoPhoto(
            id: id,
            imageFileName: imageFileName,
            videoFileName: videoFileName,
            mediaKind: .twoSecondVideo,
            caption: caption,
            senderName: senderName,
            senderEmoji: senderEmoji,
            createdAt: .now,
            isIncoming: false,
            isSynced: false
        )
        context.insert(photo)
        context.insert(PendingUpload(photoID: id))
        try context.save()
        return photo
    }

    static func loadImage(fileName: String) -> UIImage? {
        UIImage(contentsOfFile: photoURL(fileName: fileName).path)
    }

    static func photoDirectoryURL() -> URL {
        let baseURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return baseURL.appendingPathComponent("PittoPhotos", isDirectory: true)
    }

    static func photoURL(fileName: String) -> URL {
        photoDirectoryURL().appendingPathComponent(fileName)
    }

    static func deleteAll(photos: [PittoPhoto], context: ModelContext) throws {
        for photo in photos {
            try? FileManager.default.removeItem(at: photoURL(fileName: photo.imageFileName))
            if let videoFileName = photo.videoFileName {
                try? FileManager.default.removeItem(at: photoURL(fileName: videoFileName))
            }
            context.delete(photo)
        }
        try context.save()
        try? SharedWidgetStore.writeSnapshot(.placeholder)
        WidgetCenter.shared.reloadAllTimelines()
    }
}

enum AdService {
    static let appID = "ca-app-pub-3940256099942544~1458002511"
    static let nativeHistoryUnitID = "ca-app-pub-3940256099942544/3986624511"
    static let interstitialDailyUnitID = "ca-app-pub-3940256099942544/4411468910"
    static let rewardedThemeTrialUnitID = "ca-app-pub-3940256099942544/1712485313"

    static func shouldInitializeAds(isPlus: Bool) -> Bool {
        !isPlus
    }
}

@MainActor
final class PurchaseService: ObservableObject {
    static let shared = PurchaseService()

    @Published private(set) var activePlan: PittoPlan = .free

    func refreshEntitlements() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               PittoPlan.plusProductIDs.contains(transaction.productID) {
                activePlan = transaction.productID.contains("yearly") ? .plusYearly : .plusMonthly
                UserDefaults.standard.set(activePlan.rawValue, forKey: "activePlan")
                return
            }
        }
        activePlan = .free
        UserDefaults.standard.set(PittoPlan.free.rawValue, forKey: "activePlan")
    }
}

@MainActor
enum NotificationCoordinator {
    static func requestAuthorizationIfNeeded() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
            return true
        }

        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func schedulePhotoDelivered(partnerName: String) {
        let content = UNMutableNotificationContent()
        content.title = "Pittoが届きました"
        content.body = "\(partnerName)のホーム画面に写真を送りました。"
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "photo-delivered-\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        UNUserNotificationCenter.current().add(request)
    }

    static func scheduleNudge(partnerName: String) {
        let content = UNMutableNotificationContent()
        content.title = "いまの送って"
        content.body = "\(partnerName)から写真のおねだりが届きました。"
        content.sound = .default
        let request = UNNotificationRequest(
            identifier: "nudge-\(UUID().uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        UNUserNotificationCenter.current().add(request)
    }
}

enum AnniversaryFormatter {
    static func currentText(now: Date = .now) -> String? {
        let rawValue = UserDefaults.standard.double(forKey: "anniversaryDateTimeInterval")
        guard rawValue > 0 else {
            return nil
        }
        let date = Date(timeIntervalSince1970: rawValue)
        let days = Calendar.current.dateComponents([.day], from: date, to: now).day ?? 0
        guard days >= 0 else { return nil }
        return "今日で\(days + 1)日目"
    }
}

enum QRCodeFactory {
    static func makeImage(from string: String) -> UIImage {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        let context = CIContext()
        guard let outputImage = filter.outputImage,
              let cgImage = context.createCGImage(outputImage.transformed(by: CGAffineTransform(scaleX: 12, y: 12)), from: outputImage.extent.applying(CGAffineTransform(scaleX: 12, y: 12)))
        else {
            return UIImage(systemName: "qrcode") ?? UIImage()
        }
        return UIImage(cgImage: cgImage)
    }
}

actor CloudPairService {
    static let shared = CloudPairService()

    func accountStatus() async -> CKAccountStatus {
        guard let container = makeContainer() else {
            return .couldNotDetermine
        }
        do {
            return try await container.accountStatus()
        } catch {
            return .couldNotDetermine
        }
    }

    func createInvite(displayName: String, emoji: String) async throws -> URL {
        guard let container = makeContainer() else {
            throw CKError(.notAuthenticated)
        }
        let database = container.privateCloudDatabase
        let zoneID = CKRecordZone.ID(zoneName: PittoConstants.pairZoneName, ownerName: CKCurrentUserDefaultName)
        let zone = CKRecordZone(zoneID: zoneID)
        _ = try? await database.modifyRecordZones(saving: [zone], deleting: [])

        let recordID = CKRecord.ID(recordName: "pair-root", zoneID: zoneID)
        let root = CKRecord(recordType: "PairProfile", recordID: recordID)
        root["displayName"] = displayName as CKRecordValue
        root["emoji"] = emoji as CKRecordValue
        root["createdAt"] = Date() as CKRecordValue

        let share = CKShare(rootRecord: root)
        share[CKShare.SystemFieldKey.title] = "Pittoのペア招待" as CKRecordValue
        share[CKShare.SystemFieldKey.shareType] = "com.doyoubelieveinfate.pitto.pair" as CKRecordValue
        _ = try await database.modifyRecords(saving: [root, share], deleting: [])

        guard let url = share.url else {
            throw CKError(.internalError)
        }
        return url
    }

    func acceptShare(metadata: CKShare.Metadata) {
        guard let container = makeContainer() else {
            return
        }
        let operation = CKAcceptSharesOperation(shareMetadatas: [metadata])
        operation.perShareResultBlock = { _, result in
            if case .failure(let error) = result {
                print("CloudKit share accept failed: \(error.localizedDescription)")
            }
        }
        container.add(operation)
    }

    private func makeContainer() -> CKContainer? {
        #if targetEnvironment(simulator)
        return nil
        #else
        return CKContainer(identifier: PittoConstants.cloudContainerIdentifier)
        #endif
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: NSObject, UIWindowSceneDelegate {
    func windowScene(_ windowScene: UIWindowScene, userDidAcceptCloudKitShareWith cloudKitShareMetadata: CKShare.Metadata) {
        Task {
            await CloudPairService.shared.acceptShare(metadata: cloudKitShareMetadata)
            await MainActor.run {
                UserDefaults.standard.set(true, forKey: "hasPair")
                UserDefaults.standard.set("ペア", forKey: "partnerName")
                UserDefaults.standard.set("💞", forKey: "partnerEmoji")
            }
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    var onImage: (UIImage) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        picker.cameraCaptureMode = .photo
        picker.allowsEditing = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onImage: onImage)
    }

    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        var onImage: (UIImage) -> Void

        init(onImage: @escaping (UIImage) -> Void) {
            self.onImage = onImage
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                onImage(image)
            }
            picker.dismiss(animated: true)
        }
    }
}

struct QRScannerView: UIViewControllerRepresentable {
    var onCode: (String) -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            return QRScannerFallbackController(onCode: onCode)
        }
        let controller = QRScannerController()
        controller.onCode = onCode
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

final class QRScannerFallbackController: UIViewController {
    private let onCode: (String) -> Void

    init(onCode: @escaping (String) -> Void) {
        self.onCode = onCode
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let label = UILabel()
        label.text = "SimulatorではQR読取の代わりに招待リンクを貼り付けてください。"
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

final class QRScannerController: UIViewController, @preconcurrency AVCaptureMetadataOutputObjectsDelegate {
    var onCode: ((String) -> Void)?
    private let session = AVCaptureSession()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input)
        else {
            return
        }
        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        output.metadataObjectTypes = [.qr]

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        session.startRunning()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        view.layer.sublayers?.first?.frame = view.bounds
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let object = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = object.stringValue
        else {
            return
        }
        session.stopRunning()
        onCode?(value)
        dismiss(animated: true)
    }
}

struct NativeAdCard: View {
    var isPlus: Bool

    var body: some View {
        if !isPlus {
            PittoCard {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sponsored")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Text("Plusで広告を非表示")
                        .font(.headline)
                    Text("無料プランでは履歴画面にだけ控えめなおすすめ枠を表示します。カメラ画面には出しません。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityIdentifier("history.nativeAd")
        }
    }
}
