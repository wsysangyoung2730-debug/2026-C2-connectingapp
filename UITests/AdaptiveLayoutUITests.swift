import XCTest

@MainActor
final class AdaptiveLayoutUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    private func launch() -> XCUIApplication {
        XCUIDevice.shared.orientation = .portrait
        let app = XCUIApplication()
        app.launchArguments = ["-naldam-ui-testing", "-naldam-seeded-ui", "-naldam-store-screenshot"]
        app.launch()
        XCTAssertTrue(app.buttons["home.today"].waitForExistence(timeout: 15))
        return app
    }

    func testJournalDraftSurvivesRotation() {
        let app = launch()
        app.buttons["home.today"].tap()
        let answer = app.textViews["journal.answer"]
        XCTAssertTrue(answer.waitForExistence(timeout: 5))
        answer.tap()
        answer.typeText(" A moment worth keeping.")
        let value = answer.value as? String
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        XCTAssertEqual(answer.value as? String, value)
        if app.buttons["완료"].exists { app.buttons["완료"].tap() }
        let save = app.buttons["journal.save"]
        for _ in 0..<5 where !save.isHittable { app.swipeUp() }
        XCTAssertTrue(save.isHittable)
        save.tap()
        XCTAssertTrue(app.staticTexts["기록을 저장했어요"].waitForExistence(timeout: 5))
    }

    func testConversationSelectionAndDraftSurviveRotation() {
        let app = launch()
        app.buttons["tab.conversations"].tap()
        let room = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "conversation.")).firstMatch
        XCTAssertTrue(room.waitForExistence(timeout: 8))
        room.tap()
        let draft = app.textFields["대화 메시지"]
        XCTAssertTrue(draft.waitForExistence(timeout: 5))
        draft.tap()
        draft.typeText("A quiet hello")
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        XCTAssertTrue(app.buttons["대화 관리"].exists)
        XCTAssertEqual(draft.value as? String, "A quiet hello")
    }
}
