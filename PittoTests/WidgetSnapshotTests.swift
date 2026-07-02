import XCTest
@testable import Pitto

final class WidgetSnapshotTests: XCTestCase {
    func testWidgetSnapshotRoundTrips() throws {
        let snapshot = PittoWidgetSnapshot(
            imageFileName: "photo.jpg",
            senderEmoji: "🌸",
            senderName: "ミナ",
            moodEmoji: "🥰",
            relativeTimeText: "2分前",
            frameName: "sakura",
            anniversaryText: "今日で365日目",
            lastReaction: "❤️",
            updatedAt: Date(timeIntervalSince1970: 1_234)
        )

        let data = try JSONEncoder().encode(snapshot)
        let decoded = try JSONDecoder().decode(PittoWidgetSnapshot.self, from: data)

        XCTAssertEqual(decoded, snapshot)
    }

    func testPlaceholderInvitesPair() {
        XCTAssertNil(PittoWidgetSnapshot.placeholder.imageFileName)
        XCTAssertEqual(PittoWidgetSnapshot.placeholder.relativeTimeText, "ペアを招待")
    }
}
