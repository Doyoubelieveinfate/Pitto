import XCTest

@MainActor
final class PittoUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testOnboardingScenario() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestReset"]
        app.launch()

        XCTAssertTrue(app.staticTexts["LINEを開かなくても、ホーム画面にあの子がいる。"].waitForExistence(timeout: 5))
        app.buttons["onboarding.next"].tap()
        XCTAssertTrue(app.staticTexts["最初に必要な許可"].waitForExistence(timeout: 5))
        app.buttons["onboarding.next"].tap()
        XCTAssertTrue(app.staticTexts["ペアを招待したら準備完了"].waitForExistence(timeout: 5))
        app.buttons["onboarding.next"].tap()
        XCTAssertTrue(app.buttons["camera.shutter"].waitForExistence(timeout: 5))
    }

    func testCaptureEditSendHistorySettingsScenario() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestReset", "-UITestOnboarded", "-UITestMockCamera"]
        app.launch()

        XCTAssertTrue(app.buttons["camera.shutter"].waitForExistence(timeout: 5))
        app.buttons["camera.shutter"].tap()
        XCTAssertTrue(app.textFields["editor.caption"].waitForExistence(timeout: 5))
        app.textFields["editor.caption"].tap()
        app.textFields["editor.caption"].typeText("今日のPitto")
        app.buttons["editor.send"].tap()

        XCTAssertTrue(app.staticTexts["ホーム画面に届けました"].waitForExistence(timeout: 6))
        app.segmentedControls["main.panePicker"].buttons.element(boundBy: 0).tap()
        XCTAssertFalse(app.staticTexts["まだ写真がありません"].waitForExistence(timeout: 2))

        app.segmentedControls["main.panePicker"].buttons.element(boundBy: 2).tap()
        XCTAssertTrue(app.staticTexts["プロフィール"].waitForExistence(timeout: 5))
        app.swipeUp()
        XCTAssertTrue(app.staticTexts["安全と審査対応"].waitForExistence(timeout: 5))
    }

    func testPaywallAndPairInviteScenario() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestReset", "-UITestOnboarded"]
        app.launch()

        app.buttons["toolbar.invite"].tap()
        XCTAssertTrue(app.staticTexts["ペア設定"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["pair.createInvite"].exists)
        app.buttons["閉じる"].tap()

        app.segmentedControls["main.panePicker"].buttons.element(boundBy: 2).tap()
        app.buttons["ペイウォールを表示"].tap()
        XCTAssertTrue(app.staticTexts["Pitto Plus"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.otherElements["paywall.subscriptionStore"].waitForExistence(timeout: 5))
    }

    func testGroupMoodAndReportScenario() {
        let app = XCUIApplication()
        app.launchArguments = ["-UITestReset", "-UITestOnboarded", "-UITestMockCamera"]
        app.launch()

        app.segmentedControls["main.panePicker"].buttons.element(boundBy: 2).tap()
        XCTAssertTrue(app.staticTexts["プロフィール"].waitForExistence(timeout: 5))
        app.buttons["グループ管理"].tap()
        XCTAssertTrue(app.staticTexts["グループ"].waitForExistence(timeout: 5))
        app.textFields["group.name"].tap()
        app.textFields["group.name"].typeText("Rin")
        app.buttons["追加"].tap()
        XCTAssertTrue(app.staticTexts["Rin"].waitForExistence(timeout: 5))
        app.buttons["完了"].tap()

        app.segmentedControls["main.panePicker"].buttons.element(boundBy: 1).tap()
        app.buttons["今月のふたりレポ"].tap()
        XCTAssertTrue(app.staticTexts["今月のふたりレポ"].waitForExistence(timeout: 5))
    }

    func testScreenshotLaunchArgumentsOpenExpectedSurfaces() {
        var app = XCUIApplication()
        app.launchArguments = ["-UITestReset", "-UITestOnboarded", "-ScreenshotHistory"]
        app.launch()
        XCTAssertTrue(app.staticTexts["履歴"].waitForExistence(timeout: 5))
        app.terminate()

        app = XCUIApplication()
        app.launchArguments = ["-UITestReset", "-UITestOnboarded", "-ScreenshotPaywall"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Pitto Plus"].waitForExistence(timeout: 5))
        app.terminate()

        app = XCUIApplication()
        app.launchArguments = ["-UITestReset", "-UITestOnboarded", "-ScreenshotPairSetup"]
        app.launch()
        XCTAssertTrue(app.staticTexts["ペア設定"].waitForExistence(timeout: 5))
    }
}
