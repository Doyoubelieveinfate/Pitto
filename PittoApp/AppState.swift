import Foundation
import Observation
import UIKit

@MainActor
@Observable
final class AppState {
    var selectedPane = 1
    var showingPaywall = false
    var showingPairSetup = false
    var showingThemeGallery = false
    var showingAnniversarySettings = false
    var showingMonthlyReport = false
    var showingGroupManagement = false
    var showingVideoCapture = false
    var toast: String?
    var editorInput: EditablePhoto?
    var isSending = false
    var lastNudgeSentAt: Date?
    var lastWidgetReactionAt: Date?

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-ScreenshotHistory") {
            selectedPane = 0
        } else if arguments.contains("-ScreenshotSettings") {
            selectedPane = 2
        }
        showingPaywall = arguments.contains("-ScreenshotPaywall")
        showingPairSetup = arguments.contains("-ScreenshotPairSetup")
        showingThemeGallery = arguments.contains("-ScreenshotThemeGallery")
        showingMonthlyReport = arguments.contains("-ScreenshotMonthlyReport")
    }
}

struct EditablePhoto: Identifiable {
    let id = UUID()
    let image: UIImage
}

enum UITestBootstrap {
    static func applyIfNeeded() {
        let arguments = ProcessInfo.processInfo.arguments
        guard arguments.contains("-UITestReset"),
              let bundleID = Bundle.main.bundleIdentifier
        else {
            if arguments.contains("-UITestOnboarded") {
                UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
            }
            return
        }

        UserDefaults.standard.removePersistentDomain(forName: bundleID)
        let supportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.removeItem(at: supportURL.appendingPathComponent("PittoModel.store"))
        try? FileManager.default.removeItem(at: supportURL.appendingPathComponent("PittoModel.store-shm"))
        try? FileManager.default.removeItem(at: supportURL.appendingPathComponent("PittoModel.store-wal"))
        try? FileManager.default.removeItem(at: supportURL.appendingPathComponent("PittoPhotos"))
        if arguments.contains("-UITestOnboarded") {
            UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
            UserDefaults.standard.set(true, forKey: "hasPair")
            UserDefaults.standard.set("ミナ", forKey: "partnerName")
            UserDefaults.standard.set("🌸", forKey: "partnerEmoji")
        }
    }
}
