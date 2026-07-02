import XCTest
@testable import Pitto

final class BusinessRulesTests: XCTestCase {
    func testFreeHistoryLocksOlderThanThirtyDays() {
        let now = Date(timeIntervalSince1970: 2_000_000)
        let old = Calendar.current.date(byAdding: .day, value: -31, to: now)!

        XCTAssertTrue(HistoryAccessPolicy.isLocked(createdAt: old, indexFromNewest: 0, plan: .free, now: now))
        XCTAssertFalse(HistoryAccessPolicy.isLocked(createdAt: old, indexFromNewest: 0, plan: .plusMonthly, now: now))
    }

    func testFreeHistoryLocksAfterOneHundredPhotos() {
        let now = Date()

        XCTAssertFalse(HistoryAccessPolicy.isLocked(createdAt: now, indexFromNewest: 99, plan: .free, now: now))
        XCTAssertTrue(HistoryAccessPolicy.isLocked(createdAt: now, indexFromNewest: 100, plan: .free, now: now))
    }

    func testNudgeLimiterAllowsOncePerHour() {
        let now = Date(timeIntervalSince1970: 10_000)
        let fiftyNineMinutesAgo = now.addingTimeInterval(-(59 * 60))
        let sixtyMinutesAgo = now.addingTimeInterval(-(60 * 60))

        XCTAssertFalse(NudgeRateLimiter.canSend(lastSentAt: fiftyNineMinutesAgo, now: now))
        XCTAssertTrue(NudgeRateLimiter.canSend(lastSentAt: sixtyMinutesAgo, now: now))
    }

    func testReactionDebouncerUsesThreeSeconds() {
        let now = Date(timeIntervalSince1970: 20_000)

        XCTAssertFalse(ReactionDebouncer.canReact(lastReactionAt: now.addingTimeInterval(-2.9), now: now))
        XCTAssertTrue(ReactionDebouncer.canReact(lastReactionAt: now.addingTimeInterval(-3.0), now: now))
    }

    func testUploadRetryPolicyIsBounded() {
        XCTAssertEqual(UploadRetryPolicy.nextDelaySeconds(attempt: 0), 1)
        XCTAssertEqual(UploadRetryPolicy.nextDelaySeconds(attempt: 4), 16)
        XCTAssertEqual(UploadRetryPolicy.nextDelaySeconds(attempt: 20), 60)
    }

    func testMonthlyReportSummary() {
        let report = MonthlyPairReport(sentCount: 12, receivedCount: 10, mostUsedReaction: "❤️", streakDays: 7)

        XCTAssertEqual(report.shareTitle, "今月のふたりレポ")
        XCTAssertTrue(report.shareSummary.contains("22枚"))
        XCTAssertTrue(report.shareSummary.contains("7日"))
    }

    func testGroupPolicyAllowsUpToFiveMembers() {
        XCTAssertTrue(GroupPolicy.canAddMember(currentCount: 4))
        XCTAssertFalse(GroupPolicy.canAddMember(currentCount: 5))
        XCTAssertEqual(GroupPolicy.remainingSlots(currentCount: 3), 2)
    }

    func testVideoPolicyLimitsDurationAndFileSize() {
        XCTAssertTrue(VideoPolicy.isAllowed(duration: 2, fileSize: 2 * 1024 * 1024))
        XCTAssertFalse(VideoPolicy.isAllowed(duration: 2.1, fileSize: 100))
        XCTAssertFalse(VideoPolicy.isAllowed(duration: 1, fileSize: (2 * 1024 * 1024) + 1))
    }
}
