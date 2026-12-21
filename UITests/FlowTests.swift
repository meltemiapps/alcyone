// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import XCTest

@MainActor
final class FlowTests: XCTestCase {
    private var app: XCUIApplication!
    private let sections = ["today", "conditions", "alarms", "stories", "settings"]

    override func setUp() async throws { continueAfterFailure = false }

    /// Starts from clean data, in the middle of the Alcyone days unless another date is given.
    private func launch(_ language: String = "en", now: String = "2026-12-24T10:00:00Z", more: [String] = []) {
        app = XCUIApplication()
        app.launchArguments = ["-uitest", "-now", now, "-AppleLanguages", "(\(language))", "-AppleLocale", language] + more
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 30))
    }
    private func id(_ name: String) -> XCUIElement { app.descendants(matching: .any)[name].firstMatch }
    private func see(_ e: XCUIElement, _ message: String = "", line: UInt = #line) { XCTAssertTrue(e.waitForExistence(timeout: 15), "\(e) \(message)", line: line) }

    /// Tabs on iPhone, sidebar on iPad.
    private func go(_ section: String) {
        let row = id("go-\(section)")
        if app.tabBars.firstMatch.waitForExistence(timeout: 3) { app.tabBars.buttons.element(boundBy: sections.firstIndex(of: section)!).tap() }
        else {
            if !row.waitForExistence(timeout: 3) { app.navigationBars.buttons.firstMatch.tap() }
            see(row); row.tap()
        }
    }
    /// Scrolls until the element can be tapped, then taps it.
    private func tap(_ name: String, line: UInt = #line) {
        let e = id(name)
        for _ in 0..<8 where !(e.exists && e.isHittable) { app.swipeUp(velocity: .slow) }
        XCTAssertTrue(e.isHittable, "\(name) cannot be tapped", line: line)
        e.tap()
    }
    private func shot(_ name: String) { let a = XCTAttachment(screenshot: app.screenshot()); a.name = name; a.lifetime = .keepAlways; add(a) }

    func testLaunchShowsTheAlcyoneDays() {
        launch()
        see(id("headline")); XCTAssertEqual(id("headline").label, "Day 11 of 15")
        XCTAssertTrue(id("choose-place").label.contains("Athens"))
        shot("today")
    }

    func testBeforeTheAlcyoneDays() {
        launch(now: "2026-12-10T10:00:00Z")
        see(id("headline")); XCTAssertEqual(id("headline").label, "Days to go: 4")
    }

    func testEverySectionOpens() {
        launch()
        for s in sections { go(s); shot(s) }
        go("stories"); tap("story-myth"); see(app.staticTexts["Alcyone and Ceyx"])
    }

    func testPleiadesTonightAndChart() {
        launch(now: "2026-12-21T18:00:00Z")
        tap("pleiades-tonight")
        see(id("tonight")); see(id("night-verdict"))
        shot("pleiades-top")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'night'")).firstMatch.exists)
        tap("tonight"); shot("pleiades-tonight")
        tap("star-chart"); shot("pleiades-chart")
        tap("finder-chart"); shot("pleiades-finder")
        see(id("star-chart")); XCTAssertTrue(id("star-chart").value.debugDescription.contains("Merope"))
        tap("star-Merope"); see(id("star-note")); XCTAssertTrue(id("star-note").label.contains("NGC 1435"))
        tap("moon-passes"); shot("pleiades-moon")
        tap("story-pictures"); see(id("beat-1")); shot("story-1")
    }

    func testStoryInPicturesInGreekAndSpanish() {
        for (language, title) in [("el", "Ο βασιλιάς φεύγει"), ("es", "El rey se marcha")] {
            launch(language); go("stories"); tap("open-story-pictures")
            // On iPad the first tap can land while the sidebar is still closing.
            if !app.staticTexts[title].waitForExistence(timeout: 5) { tap("open-story-pictures") }
            see(app.staticTexts[title], language); shot("story-\(language)")
            for i in [4, 8] { tap("beat-\(i)") }
            app.terminate()
        }
    }

    func testDeviceLanguageIsUsedWhenSupported() {
        for (language, text) in [("en", "Alcyone collects nothing."), ("el", "Η Alcyone δεν συλλέγει τίποτα."), ("fr", "Alcyone ne collecte rien."), ("de", "Alcyone sammelt nichts."), ("es", "Alcyone no recopila nada."), ("it", "Alcyone non raccoglie nulla."), ("sv", "Alcyone samlar inte in något."), ("pl", "Alcyone niczego nie zbiera."), ("pt-PT", "A Alcyone não recolhe nada."), ("nl", "Alcyone verzamelt niets.")] {
            launch(language); go("settings"); tap("privacy"); see(id("collects-nothing")); XCTAssertEqual(id("collects-nothing").label, text, language)
            app.terminate()
        }
    }

    func testUnsupportedLanguageFallsBack() {
        launch("ja"); go("settings"); tap("privacy"); see(id("collects-nothing")); XCTAssertEqual(id("collects-nothing").label, "Alcyone collects nothing.")
    }

    func testLanguageCanBeChangedInTheApp() {
        launch(); go("settings")
        see(id("language")); id("language").tap()
        let greek = app.buttons["Ελληνικά"].firstMatch
        see(greek); greek.tap()
        see(app.navigationBars["Ρυθμίσεις"]); shot("settings-greek")
    }

    func testPrivacyScreenPassesItsOwnCheck() {
        launch(); go("settings"); tap("privacy")
        see(id("audit-passed")); shot("privacy")
    }

    func testLicenceScreen() {
        launch(); go("settings"); tap("license")
        see(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'GNU GENERAL PUBLIC LICENSE'")).firstMatch)
    }

    func testChoosingAPlaceChangesTheDays() {
        launch(); see(id("choose-place")); id("choose-place").tap()
        let search = app.searchFields.firstMatch
        see(search); search.tap(); search.typeText("Rhodes")
        let place = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH 'place-' AND label CONTAINS 'Rhodes'")).firstMatch
        see(place); place.tap()
        let chosen = app.descendants(matching: .any).matching(NSPredicate(format: "identifier == 'choose-place' AND label CONTAINS 'Rhodes'")).firstMatch
        see(chosen)
    }

    func testConditionsByHandGiveAScore() {
        launch(); go("conditions"); tap("enter-by-hand"); see(id("save-conditions")); id("save-conditions").tap()
        see(id("score")); shot("score")
    }

    func testForecastIsOffAtFirst() {
        launch(); go("conditions")
        let toggle = app.switches["forecast-toggle"].firstMatch
        see(toggle); XCTAssertEqual(toggle.value as? String, "0")
    }

    func testAlarmIsAddedPlannedAndDeleted() {
        launch(now: "2026-12-10T10:00:00Z"); go("alarms"); tap("add-alarm"); see(id("save-alarm")); id("save-alarm").tap()
        see(id("alarm-firstDay")); see(id("next-alarm")); shot("alarms")
        id("alarm-firstDay").tap(); see(id("delete-alarm")); id("delete-alarm").tap()
        XCTAssertTrue(id("alarm-firstDay").waitForNonExistence(timeout: 10))
    }

    func testLiveActivityStartsAndStops() throws {
        launch()
        see(id("headline")); let b = id("live-activity")
        for _ in 0..<6 where !(b.exists && b.isHittable) { app.swipeUp(velocity: .slow) }
        try XCTSkipUnless(b.exists, "This device has Live Activities turned off")
        b.tap(); see(app.buttons["Remove from Lock Screen"]); app.buttons["Remove from Lock Screen"].tap(); see(app.buttons["Follow on Lock Screen"])
    }

    func testLargestTextKeepsEverySectionUsable() {
        launch(more: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"])
        for s in sections { go(s); shot("large-\(s)") }
    }

    /// Sample weather and alarms, in both main languages. scripts/store-shots.sh uses these pictures for the App Store.
    func testSampleContentInGreekAndEnglish() {
        for l in ["el", "en"] {
            launch(l, more: ["-demo"])
            for s in sections { go(s); sleep(1); shot("\(l)-\(s)") }
            go("alarms"); see(id("next-alarm")); see(id("alarm-solstice"))
            go("stories"); tap("story-bird"); sleep(1); shot("\(l)-story")
            app.terminate()
            launch(l, more: ["-demo"]); go("stories"); tap("open-pleiades"); tap("tonight"); tap("star-chart"); sleep(1); shot("\(l)-pleiades")
            app.terminate()
            launch(l, more: ["-demo"]); go("stories"); tap("open-story-pictures"); see(id("beat-1")); sleep(1); shot("\(l)-pictures")
            app.terminate()
        }
    }
}
