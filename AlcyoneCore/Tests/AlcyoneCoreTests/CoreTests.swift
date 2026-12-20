// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import XCTest

final class CoreTests: XCTestCase {
    private let athens = PlaceCatalog.athens
    private func utc(_ s: String) -> Date { ISO8601DateFormatter().date(from: s)! }
    private func local(_ d: Date, _ p: Place) -> DateComponents { HalcyonWindow.calendar(p.timeZone).dateComponents([.year, .month, .day, .hour, .minute], from: d) }

    // MARK: Solstice and window
    func testSolsticeMatchesPublishedTimes() {
        for (year, time) in [(2024, "2024-12-21T09:21:00Z"), (2025, "2025-12-21T15:03:00Z"), (2026, "2026-12-21T20:50:00Z"), (2027, "2027-12-22T02:42:00Z")] {
            XCTAssertEqual(Solstice.winter(year: year).timeIntervalSince(utc(time)), 0, accuracy: 120, "\(year)")
        }
        XCTAssertEqual(Solstice.winter(year: 2026, hemisphere: .southern).timeIntervalSince(utc("2026-06-21T08:25:00Z")), 0, accuracy: 120)
    }
    func testWindowInAthens2026() {
        let w = HalcyonWindow(year: 2026, place: athens)
        XCTAssertEqual(w.days.count, 15)
        XCTAssertEqual([local(w.start, athens).day, local(w.day(0), athens).day, local(w.lastDay, athens).day], [14, 21, 28])
        XCTAssertEqual(local(w.start, athens).hour, 0)
        XCTAssertTrue(w.contains(w.start)); XCTAssertTrue(w.contains(w.end - 1)); XCTAssertFalse(w.contains(w.end)); XCTAssertFalse(w.contains(w.start - 1))
    }
    func testSolsticeDayDependsOnTheTimeZone() {
        // 2027-12-22 02:42 UTC is still the 21st in the Azores and the 22nd in Athens.
        let azores = Place(id: "x", name: "Azores", country: "PT", latitude: 37.7, longitude: -25.7, zone: "America/New_York", isCoastal: true)
        XCTAssertEqual(local(HalcyonWindow(year: 2027, place: azores).day(0), azores).day, 21)
        XCTAssertEqual(local(HalcyonWindow(year: 2027, place: athens).day(0), athens).day, 22)
    }
    func testStatusThroughTheYear() {
        XCTAssertEqual(HalcyonStatus(at: utc("2026-12-13T21:59:59Z"), place: athens), .before(daysLeft: 1))
        XCTAssertEqual(HalcyonStatus(at: utc("2026-12-13T22:00:00Z"), place: athens), .during(day: 1))
        XCTAssertEqual(HalcyonStatus(at: utc("2026-12-21T12:00:00Z"), place: athens), .during(day: 8))
        XCTAssertEqual(HalcyonStatus(at: utc("2026-12-28T21:59:59Z"), place: athens), .during(day: 15))
        guard case .before(let n) = HalcyonStatus(at: utc("2026-12-28T22:00:00Z"), place: athens) else { return XCTFail("the days should be over") }
        XCTAssertEqual(n, 351)                                  // 29 December 2026 to 15 December 2027
    }
    func testSouthernHemisphereUsesJune() {
        let p = Place.here(latitude: -33.9, longitude: 151.2, zone: TimeZone(identifier: "Australia/Sydney")!)
        XCTAssertEqual(p.hemisphere, .southern); XCTAssertEqual(p.country, "")
        XCTAssertEqual(local(HalcyonWindow.current(at: utc("2026-01-05T00:00:00Z"), place: p).solstice, p).month, 6)
    }
    func testClimateSeasonIsOnlyForGreeceAndCyprus() {
        for (d, inside) in [("2026-12-14T12:00:00Z", false), ("2026-12-15T12:00:00Z", true), ("2027-01-20T12:00:00Z", true), ("2027-02-15T12:00:00Z", true), ("2027-02-16T12:00:00Z", false)] {
            XCTAssertEqual(ClimateSeason.contains(utc(d), place: athens), inside, d)
        }
        XCTAssertFalse(ClimateSeason.contains(utc("2027-01-20T12:00:00Z"), place: PlaceCatalog.place("oslo")!))
    }

    // MARK: Places
    func testPlaces() {
        XCTAssertGreaterThanOrEqual(PlaceCatalog.countries.count, 45)
        XCTAssertEqual(Set(PlaceCatalog.all.map(\.id)).count, PlaceCatalog.all.count)
        for p in PlaceCatalog.all { XCTAssertNotNil(TimeZone(identifier: p.zone), p.name); XCTAssertNotNil(p.greekName, p.name); XCTAssertEqual(PlaceCatalog.nearest(latitude: p.latitude, longitude: p.longitude).country.isEmpty, false) }
        XCTAssertEqual(PlaceCatalog.initial(region: "CY").country, "CY"); XCTAssertEqual(PlaceCatalog.initial(region: "JP").id, "athens")
        XCTAssertEqual(athens.title(language: "el"), "Αθήνα"); XCTAssertEqual(athens.title(language: "fr"), "Athens")
    }
    func testDevicePositionIsRounded() {
        let p = Place.here(latitude: 37.971234, longitude: 23.726789, zone: athens.timeZone)
        XCTAssertEqual([p.latitude, p.longitude], [37.97, 23.73]); XCTAssertEqual(p.country, "GR"); XCTAssertTrue(p.isCoastal)
    }

    // MARK: Conditions
    private func day(_ high: Double = 14, _ low: Double = 6, _ wind: Double = 4, _ cloud: Double = 2, _ pressure: Double = 1024) -> DayConditions {
        DayConditions(day: .now, maxTemperature: high, minTemperature: low, windKnots: wind, cloudOktas: cloud, pressure: pressure)
    }
    func testPublishedLimits() {
        XCTAssertEqual(HalcyonScore(day(12, 4, 6, 3.2), place: athens).verdict, .halcyon)
        XCTAssertEqual(HalcyonScore(day(12, 4, 6, 3.2, 990), place: athens).verdict, .halcyon, "pressure is not part of the definition")
        for c in [day(11.9), day(14, 3.9), day(14, 6, 6.1), day(14, 6, 4, 3.3)] { XCTAssertNotEqual(HalcyonScore(c, place: athens).verdict, .halcyon) }
        XCTAssertEqual(HalcyonScore(day(), place: athens).total, 100)
        XCTAssertEqual(HalcyonScore(day(1, -6, 35, 8, 985), place: athens).total, 0)
    }
    func testWindLowersTheScoreMoreByTheSea() {
        let inland = PlaceCatalog.place("ioannina")!
        XCTAssertLessThan(HalcyonScore(day(14, 6, 20), place: athens).total, HalcyonScore(day(14, 6, 20), place: inland).total)
    }
    func testLatitudeEasesTemperatureOnly() {
        let a = HalcyonCriteria(place: athens), o = HalcyonCriteria(place: PlaceCatalog.place("oslo")!)
        XCTAssertFalse(a.isAdjusted); XCTAssertEqual([a.maxTemperature, a.minTemperature], [12, 4])
        XCTAssertTrue(o.isAdjusted); XCTAssertEqual([o.maxTemperature, o.minTemperature], [4, -4]); XCTAssertEqual(o.windKnots, a.windKnots)
    }
    func testBeaufort() { XCTAssertEqual([0, 1, 5, 6, 10, 16, 33, 34, 63, 64].map { day(14, 6, $0).beaufort }, [0, 1, 2, 2, 3, 4, 7, 8, 11, 12]) }

    // MARK: Forecast
    func testForecastRequestSaysOnlyWhatItMust() throws {
        let here = Place(id: "here", name: "", country: "GR", latitude: 37.971234, longitude: 23.726789, zone: "Europe/Athens", isCoastal: true)
        let r = ForecastClient.request(for: here)
        XCTAssertEqual(r.url?.absoluteString, "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=37.97&lon=23.73")
        XCTAssertNil(r.httpBody); XCTAssertFalse(r.httpShouldHandleCookies); XCTAssertEqual(r.allHTTPHeaderFields?.keys.sorted(), ["User-Agent"])
    }
    func testForecastParsing() async throws {
        let steps = (0..<48).map { h in
            let t = ISO8601DateFormatter().string(from: utc("2026-12-20T22:00:00Z") + Double(h) * 3600), second = h >= 24
            return #"{"time":"\#(t)","data":{"instant":{"details":{"air_pressure_at_sea_level":1025,"air_temperature":\#(second ? 3 : 6 + h % 10),"cloud_area_fraction":\#(second ? 100 : 25),"wind_speed":\#(second ? 10 : 2)}}}}"#
        }
        let json = #"{"properties":{"timeseries":[\#(steps.joined(separator: ","))]}}"#
        let days = try await ForecastClient { _ in (Data(json.utf8), 200) }.days(for: athens)
        XCTAssertEqual(days.count, 2)
        XCTAssertEqual(days[0].cloudOktas, 2, accuracy: 0.01); XCTAssertEqual(days[0].windKnots, 3.89, accuracy: 0.01); XCTAssertEqual(days[0].maxTemperature, 15)
        XCTAssertEqual(days.map { HalcyonScore($0, place: athens).verdict }, [.halcyon, .unsettled])
    }
    func testForecastErrors() async {
        for (body, status, expected) in [("", 403, ForecastClient.Failure.badResponse(403)), ("<html>", 200, .unreadable)] {
            do { _ = try await ForecastClient { _ in (Data(body.utf8), status) }.days(for: athens); XCTFail("should fail") }
            catch { XCTAssertEqual(error as? ForecastClient.Failure, expected) }
        }
    }

    // MARK: Alarms
    private func plan(_ alarms: [HalcyonAlarm], quiet: QuietHours = QuietHours(), now: String = "2026-12-01T00:00:00Z", forecast: [DayConditions] = []) -> [PlannedAlarm] {
        var s = AppState(place: athens); s.alarms = alarms; s.quiet = quiet; s.forecast = forecast
        return AlarmPlanner.plan(s, now: utc(now))
    }
    func testAlarmDates() {
        let p = plan([HalcyonAlarm(moment: .firstDay, minutes: 450, leadDays: 2), HalcyonAlarm(moment: .solstice), HalcyonAlarm(moment: .lastDay), HalcyonAlarm(moment: .lastDay, isOn: false)])
        XCTAssertEqual(p.prefix(3).map { let c = local($0.date, athens); return [c.day!, c.hour!, c.minute!] }, [[12, 7, 30], [21, 9, 0], [28, 9, 0]])
        XCTAssertEqual(p.count, 6, "this winter and the next")
        XCTAssertEqual(Set(p.map(\.id)).count, 6)
    }
    func testPassedAlarmsMoveToNextYear() {
        XCTAssertEqual(local(plan([HalcyonAlarm(moment: .solstice)], now: "2026-12-21T07:00:01Z")[0].date, athens).year, 2027)
    }
    func testEveryDayRingsFifteenTimesAWinterAndNeverPassesTheSystemLimit() {
        XCTAssertEqual(plan([HalcyonAlarm(moment: .everyDay)]).filter { local($0.date, athens).year == 2026 }.count, 15)
        XCTAssertEqual(plan((0..<5).map { _ in HalcyonAlarm(moment: .everyDay) }).count, AlarmPlanner.limit)
    }
    func testQuietHours() {
        let night = QuietHours(isOn: true, start: 22 * 60, end: 8 * 60)
        func first(_ m: Int, _ q: QuietHours) -> [Int] { let c = local(plan([HalcyonAlarm(moment: .solstice, minutes: m)], quiet: q)[0].date, athens); return [c.day!, c.hour!, c.minute!] }
        XCTAssertEqual(first(6 * 60, night), [21, 8, 0]); XCTAssertEqual(first(23 * 60, night), [22, 8, 0]); XCTAssertEqual(first(12 * 60, night), [21, 12, 0])
        XCTAssertEqual(first(8 * 60, night), [21, 8, 0]); XCTAssertEqual(first(6 * 60, QuietHours()), [21, 6, 0])
        XCTAssertEqual(first(14 * 60, QuietHours(isOn: true, start: 13 * 60, end: 16 * 60 + 30)), [21, 16, 30])
    }
    func testAlarmForAnotherPlaceUsesItsClock() {
        let p = plan([HalcyonAlarm(moment: .solstice, placeID: "lisbon")])[0]
        XCTAssertEqual(p.place.id, "lisbon"); XCTAssertEqual(local(p.date, p.place).hour, 9); XCTAssertEqual(local(p.date, athens).hour, 11)
    }
    func testFairDayFollowsTheForecast() {
        var good = day(), bad = day(5, 0, 30, 8)
        good.day = HalcyonWindow.calendar(athens.timeZone).startOfDay(for: utc("2026-12-05T12:00:00Z")); bad.day = good.day + 86400
        XCTAssertEqual(plan([HalcyonAlarm(moment: .fairDay)], forecast: [good, bad]).map(\.day), [good.day])
        XCTAssertTrue(plan([HalcyonAlarm(moment: .fairDay)]).isEmpty)
    }

    // MARK: Data on disk
    func testStoreRoundTripAndUnreadableFile() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString); defer { try? FileManager.default.removeItem(at: folder) }
        let store = Store(folder: folder)
        var s = AppState(place: PlaceCatalog.place("chania")!); s.alarms = [HalcyonAlarm(moment: .everyDay, sound: .waves)]; s.quiet.isOn = true
        try store.save(s); XCTAssertEqual(store.load(), s)
        try Data("broken".utf8).write(to: folder.appending(path: "state.json")); XCTAssertTrue(store.load().alarms.isEmpty)
        XCTAssertEqual(try String(contentsOf: folder.appending(path: "state-unreadable.json"), encoding: .utf8), "broken")
    }
    func testANewPlaceForgetsTheOldWeather() {
        var s = AppState(place: athens); s.forecast = [day()]; s.observation = day(); s.forecastDate = .now
        s.move(to: PlaceCatalog.place("rhodes")!)
        XCTAssertTrue(s.forecast.isEmpty); XCTAssertNil(s.observation); XCTAssertNil(s.forecastDate)
    }
    func testForecastIsOffByDefault() { XCTAssertFalse(AppState(place: athens).usesForecast) }

    // MARK: Languages and stories
    func testLanguageResolution() {
        for (tag, code) in [("el-GR", "el"), ("en-GB", "en"), ("fr-CH", "fr"), ("de-AT", "de"), ("es-ES", "es"), ("it-IT", "it"), ("sv-SE", "sv"), ("pl-PL", "pl"), ("pt-BR", "pt-PT"), ("pt-PT", "pt-PT"),
                            ("nl-BE", "nl"), ("nn-NO", "nb"), ("no", "nb"), ("sr-Latn-RS", "sr"), ("ja-JP", "en"), ("zh-Hans", "en"), ("", "en")] {
            XCTAssertEqual(Languages.resolve(preferred: [tag]), code, tag)
        }
        XCTAssertEqual(Languages.resolve(preferred: []), "en"); XCTAssertEqual(Languages.resolve(preferred: ["ja-JP"], fallback: "el"), "el")
        XCTAssertEqual(Languages.resolve(preferred: ["ja-JP", "fr-FR"]), "fr", "the device's second language comes before the fallback")
        XCTAssertEqual(Languages.resolve(preferred: ["de-DE"], fallback: "el"), "de")
    }
    func testEveryLanguageHasAllStories() {
        for l in Languages.supported {
            guard let a = Library.load(l) else { XCTFail("no stories in \(l)"); continue }
            XCTAssertEqual(a.map(\.id), Article.Topic.allCases, l)
            for x in a { XCTAssertFalse(x.title.isEmpty, l); XCTAssertEqual(x.paragraphs.count, 2, "\(l) \(x.id)"); XCTAssertFalse(x.paragraphs.contains { $0.count < 40 }, "\(l) \(x.id)") }
            if l != "en" { XCTAssertNotEqual(a, Library.load("en"), l) }
        }
        XCTAssertEqual(Library.articles(language: "ja"), Library.load("en"))
    }

    // MARK: Privacy
    func testAuditFindsTrackersAndAcceptsACleanApp() throws {
        let app = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString); defer { try? FileManager.default.removeItem(at: app) }
        try FileManager.default.createDirectory(at: app, withIntermediateDirectories: true)
        try Data("GNU GENERAL PUBLIC LICENSE\nVersion 3, 29 June 2007".utf8).write(to: app.appending(path: "LICENSE"))
        let manifest: [String: Any] = ["NSPrivacyTracking": false, "NSPrivacyTrackingDomains": [String](), "NSPrivacyCollectedDataTypes": [String]()]
        try PropertyListSerialization.data(fromPropertyList: manifest, format: .binary, options: 0).write(to: app.appending(path: "PrivacyInfo.xcprivacy"))
        XCTAssertTrue(PrivacyAudit.audit(bundle: app).passes)
        try Data(("xx" + PrivacyAudit.forbidden[0] + "yy").utf8).write(to: app.appending(path: "binary"))
        let found = PrivacyAudit.audit(bundle: app)
        XCTAssertEqual(found.findings.map(\.file), ["binary"]); XCTAssertEqual(found.findings.map(\.marker), [PrivacyAudit.forbidden[0]]); XCTAssertFalse(found.passes)
    }
    func testAuditNeedsALicenceAndAManifest() { XCTAssertFalse(PrivacyAudit.audit(bundle: URL(fileURLWithPath: "/nowhere")).passes) }
}
