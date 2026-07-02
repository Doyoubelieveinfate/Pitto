import Foundation

struct PittoWidgetSnapshot: Codable, Equatable, Sendable {
    var imageFileName: String?
    var senderEmoji: String
    var senderName: String
    var moodEmoji: String
    var relativeTimeText: String
    var frameName: String
    var anniversaryText: String?
    var lastReaction: String?
    var updatedAt: Date

    static let placeholder = PittoWidgetSnapshot(
        imageFileName: nil,
        senderEmoji: "💞",
        senderName: "Pitto",
        moodEmoji: "☺️",
        relativeTimeText: "ペアを招待",
        frameName: "peach",
        anniversaryText: nil,
        lastReaction: nil,
        updatedAt: .now
    )
}

enum SharedWidgetStore {
    private static let encoder = JSONEncoder()
    private static let decoder = JSONDecoder()

    static func containerURL(appGroupID: String = PittoConstants.appGroupIdentifier) -> URL {
        if let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return appGroupURL
        }

        return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    }

    static func snapshotURL(appGroupID: String = PittoConstants.appGroupIdentifier) -> URL {
        containerURL(appGroupID: appGroupID).appendingPathComponent(PittoConstants.widgetSnapshotFileName)
    }

    static func widgetImageURL(fileName: String = PittoConstants.latestWidgetImageName, appGroupID: String = PittoConstants.appGroupIdentifier) -> URL {
        containerURL(appGroupID: appGroupID).appendingPathComponent(fileName)
    }

    static func readSnapshot(appGroupID: String = PittoConstants.appGroupIdentifier) -> PittoWidgetSnapshot {
        let url = snapshotURL(appGroupID: appGroupID)
        guard let data = try? Data(contentsOf: url),
              let snapshot = try? decoder.decode(PittoWidgetSnapshot.self, from: data)
        else {
            return .placeholder
        }
        return snapshot
    }

    static func writeSnapshot(_ snapshot: PittoWidgetSnapshot, appGroupID: String = PittoConstants.appGroupIdentifier) throws {
        let directory = containerURL(appGroupID: appGroupID)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try encoder.encode(snapshot)
        try data.write(to: snapshotURL(appGroupID: appGroupID), options: [.atomic])
    }
}
