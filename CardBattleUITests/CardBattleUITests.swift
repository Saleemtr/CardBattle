import XCTest
import CoreLocation

final class CardBattleUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .landscapeLeft
        // Provide a deterministic simulated GPS fix before launching the app.
        XCUIDevice.shared.location = XCUILocation(location: CLLocation(latitude: 32.08, longitude: 34.90))

        // Accept the location permission alert if it appears
        addUIInterruptionMonitor(withDescription: "Location") { alert in
            for label in ["Allow While Using App", "בעת השימוש ביישום", "Allow Once", "פעם אחת"] {
                if alert.buttons[label].exists {
                    alert.buttons[label].tap()
                    return true
                }
            }
            return false
        }
    }

    private func attachScreenshot(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    /// First launch: "Insert name" button, no START until a name is set.
    func testFirstLaunchNameEntry() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestResetName"]
        app.launch()
        app.tap() // trigger interruption monitor if needed

        let insert = app.buttons["Insert name"]
        XCTAssertTrue(insert.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["START"].exists, "START must not appear without a name")
        attachScreenshot("1-first-launch")

        insert.tap()
        let field = app.textFields["Name"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("Gabi")
        attachScreenshot("2-name-alert")
        app.buttons["Save"].tap()

        XCTAssertTrue(app.staticTexts["Hi Gabi"].waitForExistence(timeout: 5))
        XCTAssertFalse(insert.exists)
        XCTAssertTrue(app.buttons["START"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["You play on the East side"].exists)
        attachScreenshot("3-name-saved")

        // Relaunch: name must persist
        app.terminate()
        app.launchArguments = []
        app.launch()
        XCTAssertTrue(app.staticTexts["Hi Gabi"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["Insert name"].exists)
    }

    /// Full game: 10 rounds, auto-start, scores, result screen, back to menu.
    func testFullGame() {
        // Test the West side independently with a clean player name.
        XCUIDevice.shared.location = XCUILocation(location: CLLocation(latitude: 32.08, longitude: 34.75))
        let app = XCUIApplication()
        app.launchArguments = ["-uiTestResetName"]
        app.launch()
        app.tap()

        let insert = app.buttons["Insert name"]
        XCTAssertTrue(insert.waitForExistence(timeout: 10))
        insert.tap()
        let field = app.textFields["Name"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("Gabi")
        app.buttons["Save"].tap()

        let start = app.buttons["START"]
        XCTAssertTrue(start.waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["You play on the West side"].exists)
        attachScreenshot("menu")
        start.tap()

        // Game screen: no buttons
        let round = app.staticTexts["round"]
        XCTAssertTrue(round.waitForExistence(timeout: 5))
        // Note: XCUITest waits for animations to finish before querying, so the
        // "score updates only after the flip" timing is verified visually, not here.
        attachScreenshot("game-flip-start")
        XCTAssertEqual(app.buttons.count, 0, "Game screen must have no buttons")

        sleep(1)
        attachScreenshot("game-face-up")
        sleep(3)
        attachScreenshot("game-face-down")

        // Result screen after 10 rounds * 5 sec
        let back = app.buttons["BACK TO MENU"]
        XCTAssertTrue(back.waitForExistence(timeout: 60))
        let winner = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Winner: '")).firstMatch
        let score = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'score: '")).firstMatch
        XCTAssertTrue(winner.exists)
        XCTAssertTrue(score.exists)
        print("RESULT -> \(winner.label) | \(score.label)")
        sleep(1)
        attachScreenshot("result")

        back.tap()
        XCTAssertTrue(app.buttons["START"].waitForExistence(timeout: 5))
    }
}
