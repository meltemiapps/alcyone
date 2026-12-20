// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import XCTest

/// Looks at what the app puts outside its own window: the Live Activity and the widgets in the system's gallery.
@MainActor
final class WidgetTests: XCTestCase {
    private let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    override func setUp() async throws { continueAfterFailure = false }
    private func shot(_ name: String) { let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = name; a.lifetime = .keepAlways; add(a) }

    func testLiveActivityAppearsOutsideTheApp() throws {
        let app = XCUIApplication(); app.launchArguments = ["-uitest", "-AppleLanguages", "(en)", "-AppleLocale", "en_GB"]; app.launch()
        let b = app.buttons["Follow on Lock Screen"]
        for _ in 0..<6 where !(b.exists && b.isHittable) { app.swipeUp(velocity: .slow) }
        XCTAssertTrue(b.isHittable); b.tap()
        XCTAssertTrue(app.buttons["Remove from Lock Screen"].waitForExistence(timeout: 10))
        XCUIDevice.shared.press(.home); sleep(6); shot("island")
        // Notification Centre shows the same banner as the Lock Screen.
        board.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.001)).press(forDuration: 0.1, thenDragTo: board.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.8)))
        let banner = board.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'The Alcyone days are'")).firstMatch
        let seen = banner.waitForExistence(timeout: 150)          // a simulator that has just booted can draw it late, and sometimes not at all
       ; shot("live-activity")
        XCUIDevice.shared.press(.home)
        app.activate(); let off = app.buttons["Remove from Lock Screen"]
        if off.waitForExistence(timeout: 10) { off.tap() }
        XCTAssertTrue(seen)
    }

    func testWidgetsAreInTheGallery() throws {
        XCUIApplication().launch()                      // a first launch registers the widgets
        XCUIDevice.shared.press(.home); sleep(1); XCUIDevice.shared.press(.home); sleep(1)
        board.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72)).press(forDuration: 2.5)
        let edit = board.buttons["Edit"].firstMatch
        if !edit.waitForExistence(timeout: 5) { shot("no-edit"); print(board.debugDescription); XCTFail("The Home Screen did not enter editing"); return }
        edit.tap()
        let add = board.buttons["Add Widget"].firstMatch
        XCTAssertTrue(add.waitForExistence(timeout: 5)); add.tap()
        let search = board.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 10)); search.tap(); search.typeText("Alcyone"); sleep(2); shot("gallery")
        let row = board.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Alcyone' AND elementType != %d", XCUIElement.ElementType.searchField.rawValue)).allElementsBoundByIndex.last { $0.isHittable }
        try XCTUnwrap(row).tap(); sleep(4)
        for n in 1...4 { shot("widget-\(n)"); board.swipeLeft(); sleep(2) }
        XCUIDevice.shared.press(.home)
    }

    /// A real alarm, once with the app in the background and once with it open. The app must survive both, and a tap must open it.
    func testAlarmRingsAndOpensTheApp() {
        for inFront in [false, true] {
            let app = XCUIApplication(); app.launchArguments = ["-uitest", "-ring", "25", "-AppleLanguages", "(en)", "-AppleLocale", "en_GB"]; app.launch()
            let allow = board.buttons["Allow"]
            if allow.waitForExistence(timeout: 8) { allow.tap() }
            if !inFront { XCUIDevice.shared.press(.home) }
            let alert = board.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'Winter solstice'")).firstMatch
            XCTAssertTrue(alert.waitForExistence(timeout: 60), "no alarm"); shot(inFront ? "alarm-front" : "alarm-back")
            alert.tap()
            XCTAssertTrue(app.wait(for: .runningForeground, timeout: 10)); sleep(4)
            XCTAssertEqual(app.state, .runningForeground, "the app stopped")
        }
    }
}
