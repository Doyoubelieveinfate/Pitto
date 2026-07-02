import Foundation
import SwiftData

@Model
final class PittoPhoto {
    @Attribute(.unique) var id: UUID
    var imageFileName: String
    var videoFileName: String?
    var mediaKindRaw: String = PittoMediaKind.photo.rawValue
    var widgetImageFileName: String?
    var caption: String
    var senderName: String
    var senderEmoji: String
    var createdAt: Date
    var isIncoming: Bool
    var isSynced: Bool
    var reactionsRaw: String
    var reportReason: String?

    init(
        id: UUID = UUID(),
        imageFileName: String,
        videoFileName: String? = nil,
        mediaKind: PittoMediaKind = .photo,
        widgetImageFileName: String? = nil,
        caption: String = "",
        senderName: String = "あなた",
        senderEmoji: String = "🫶",
        createdAt: Date = .now,
        isIncoming: Bool = false,
        isSynced: Bool = false,
        reactionsRaw: String = ""
    ) {
        self.id = id
        self.imageFileName = imageFileName
        self.videoFileName = videoFileName
        self.mediaKindRaw = mediaKind.rawValue
        self.widgetImageFileName = widgetImageFileName
        self.caption = caption
        self.senderName = senderName
        self.senderEmoji = senderEmoji
        self.createdAt = createdAt
        self.isIncoming = isIncoming
        self.isSynced = isSynced
        self.reactionsRaw = reactionsRaw
    }

    var reactions: [String] {
        reactionsRaw.split(separator: ",").map(String.init)
    }

    var mediaKind: PittoMediaKind {
        PittoMediaKind(rawValue: mediaKindRaw) ?? .photo
    }

    func appendReaction(_ emoji: String) {
        var values = reactions
        values.append(emoji)
        reactionsRaw = values.suffix(12).joined(separator: ",")
    }
}

enum PittoMediaKind: String, Codable, CaseIterable {
    case photo
    case twoSecondVideo
    case livePhoto
}

@Model
final class PendingUpload {
    @Attribute(.unique) var id: UUID
    var photoID: UUID
    var attempt: Int
    var createdAt: Date
    var nextRetryAt: Date

    init(photoID: UUID, attempt: Int = 0, createdAt: Date = .now) {
        self.id = UUID()
        self.photoID = photoID
        self.attempt = attempt
        self.createdAt = createdAt
        self.nextRetryAt = createdAt.addingTimeInterval(UploadRetryPolicy.nextDelaySeconds(attempt: attempt))
    }

    func markFailed(now: Date = .now) {
        attempt += 1
        nextRetryAt = now.addingTimeInterval(UploadRetryPolicy.nextDelaySeconds(attempt: attempt))
    }
}

@Model
final class PairRecord {
    @Attribute(.unique) var id: UUID
    var partnerName: String
    var partnerEmoji: String
    var shareURLString: String?
    var isBlocked: Bool
    var pairedAt: Date?
    var createdAt: Date

    init(
        partnerName: String = "たいせつな人",
        partnerEmoji: String = "💞",
        shareURLString: String? = nil,
        isBlocked: Bool = false,
        pairedAt: Date? = nil,
        createdAt: Date = .now
    ) {
        self.id = UUID()
        self.partnerName = partnerName
        self.partnerEmoji = partnerEmoji
        self.shareURLString = shareURLString
        self.isBlocked = isBlocked
        self.pairedAt = pairedAt
        self.createdAt = createdAt
    }
}

@Model
final class GroupMember {
    @Attribute(.unique) var id: UUID
    var displayName: String
    var emoji: String
    var shareURLString: String?
    var joinedAt: Date?
    var createdAt: Date
    var isBlocked: Bool

    init(
        displayName: String,
        emoji: String,
        shareURLString: String? = nil,
        joinedAt: Date? = nil,
        createdAt: Date = .now,
        isBlocked: Bool = false
    ) {
        self.id = UUID()
        self.displayName = displayName
        self.emoji = emoji
        self.shareURLString = shareURLString
        self.joinedAt = joinedAt
        self.createdAt = createdAt
        self.isBlocked = isBlocked
    }
}
