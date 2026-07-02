import Foundation

enum PittoPlan: String, CaseIterable, Identifiable {
    case free
    case plusMonthly
    case plusYearly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .free:
            "Free"
        case .plusMonthly:
            "Pitto Plus Monthly"
        case .plusYearly:
            "Pitto Plus Yearly"
        }
    }

    var shortTitle: String {
        switch self {
        case .free:
            "Free"
        case .plusMonthly:
            "Monthly"
        case .plusYearly:
            "Yearly"
        }
    }

    var fallbackPriceText: String {
        switch self {
        case .free:
            "0円"
        case .plusMonthly:
            "月480円"
        case .plusYearly:
            "年3,600円"
        }
    }

    var isPlus: Bool {
        self != .free
    }

    static let plusProductIDs = [
        "pitto.plus.monthly",
        "pitto.plus.yearly"
    ]
}

enum HistoryAccessPolicy {
    static let freeDaysLimit = 30
    static let freePhotoLimit = 100

    static func isLocked(createdAt: Date, indexFromNewest: Int, plan: PittoPlan, now: Date = .now) -> Bool {
        guard !plan.isPlus else { return false }
        let ageDays = Calendar.current.dateComponents([.day], from: createdAt, to: now).day ?? 0
        return ageDays > freeDaysLimit || indexFromNewest >= freePhotoLimit
    }

    static func lockReason(createdAt: Date, indexFromNewest: Int, plan: PittoPlan, now: Date = .now) -> String? {
        guard isLocked(createdAt: createdAt, indexFromNewest: indexFromNewest, plan: plan, now: now) else {
            return nil
        }

        let ageDays = Calendar.current.dateComponents([.day], from: createdAt, to: now).day ?? 0
        if ageDays > freeDaysLimit {
            return "30日以前の写真はPlusで見られます"
        }
        return "100枚以降の履歴はPlusで見られます"
    }
}

enum NudgeRateLimiter {
    static let minimumInterval: TimeInterval = 60 * 60

    static func canSend(lastSentAt: Date?, now: Date = .now) -> Bool {
        guard let lastSentAt else { return true }
        return now.timeIntervalSince(lastSentAt) >= minimumInterval
    }

    static func remainingText(lastSentAt: Date?, now: Date = .now) -> String? {
        guard let lastSentAt, !canSend(lastSentAt: lastSentAt, now: now) else { return nil }
        let remaining = max(0, minimumInterval - now.timeIntervalSince(lastSentAt))
        let minutes = Int(ceil(remaining / 60))
        return "あと\(minutes)分でまた送れます"
    }
}

enum ReactionDebouncer {
    static let minimumInterval: TimeInterval = 3

    static func canReact(lastReactionAt: Date?, now: Date = .now) -> Bool {
        guard let lastReactionAt else { return true }
        return now.timeIntervalSince(lastReactionAt) >= minimumInterval
    }
}

enum UploadRetryPolicy {
    static func nextDelaySeconds(attempt: Int) -> TimeInterval {
        let boundedAttempt = max(0, min(attempt, 6))
        return min(pow(2, Double(boundedAttempt)), 60)
    }
}

enum GroupPolicy {
    static let maximumMembers = 5

    static func canAddMember(currentCount: Int) -> Bool {
        currentCount < maximumMembers
    }

    static func remainingSlots(currentCount: Int) -> Int {
        max(0, maximumMembers - currentCount)
    }
}

struct MonthlyPairReport: Equatable {
    var sentCount: Int
    var receivedCount: Int
    var mostUsedReaction: String
    var streakDays: Int

    var shareTitle: String {
        "今月のふたりレポ"
    }

    var shareSummary: String {
        "\(sentCount + receivedCount)枚の写真、最多リアクションは\(mostUsedReaction)、\(streakDays)日連続。"
    }
}

enum VideoPolicy {
    static let maximumDurationSeconds: TimeInterval = 2
    static let maximumFileSizeBytes = 2 * 1024 * 1024

    static func isAllowed(duration: TimeInterval, fileSize: Int) -> Bool {
        duration <= maximumDurationSeconds && fileSize <= maximumFileSizeBytes
    }
}
