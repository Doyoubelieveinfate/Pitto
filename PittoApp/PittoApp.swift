import SwiftData
import SwiftUI

@main
struct PittoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var appState = AppState()
    private let modelContainer: ModelContainer

    init() {
        UITestBootstrap.applyIfNeeded()
        let supportURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: supportURL, withIntermediateDirectories: true)
        let schema = Schema([
            PittoPhoto.self,
            PendingUpload.self,
            PairRecord.self,
            GroupMember.self
        ])
        let configuration = ModelConfiguration(
            "PittoModel",
            schema: schema,
            groupContainer: .none,
            cloudKitDatabase: .none
        )
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appState)
                .modelContainer(modelContainer)
        }
    }
}
