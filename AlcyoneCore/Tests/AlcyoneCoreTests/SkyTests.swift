// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import XCTest

final class SkyTests: XCTestCase {
    private func utc(_ s: String) -> Date { ISO8601DateFormatter().date(from: s)! }
    private let athens = PlaceCatalog.athens

    func testMoonMatchesMeeusExample47a() {
        let m = Sky.moonEcliptic(utc("1992-04-12T00:00:00Z"))
        XCTAssertEqual(m.longitude, 133.162655, accuracy: 0.02)
        XCTAssertEqual(m.latitude, -3.229126, accuracy: 0.02)
        XCTAssertEqual(m.distance, 368409.7, accuracy: 300)
    }
    func testSunMatchesMeeusExample25a() {
        let s = Sky.sun(utc("1992-10-13T00:00:00Z"))
        XCTAssertEqual(s.ra, 198.38083, accuracy: 0.01)
        XCTAssertEqual(s.dec, -7.78507, accuracy: 0.01)
    }
    func testPrecessionMatchesMeeusExample21b() {
        // θ Persei from J2000 to 2028 November 13.19 TD.
        let p = Sky.precess(ra: 41.054063, dec: 49.227750, to: utc("2028-11-13T04:33:36Z"))
        XCTAssertEqual(p.ra, 41.547214, accuracy: 0.01)
        XCTAssertEqual(p.dec, 49.348483, accuracy: 0.01)
    }
    func testMoonPhases() {
        XCTAssertLessThan(Sky.moonPhase(utc("2024-04-08T18:21:00Z")).illuminated, 0.01)       // new Moon, total solar eclipse
        XCTAssertGreaterThan(Sky.moonPhase(utc("2024-01-25T17:54:00Z")).illuminated, 0.99)    // full Moon
        XCTAssertTrue(Sky.moonPhase(utc("2024-04-12T00:00:00Z")).waxing)
    }
    func testClusterClimbsHighOverAthensInWinter() {
        XCTAssertEqual(Pleiades.highest(latitude: athens.latitude), 76.1, accuracy: 0.2)
        let night = PleiadesNight(evening: utc("2026-12-21T12:00:00Z"), place: athens)
        XCTAssertNotNil(night.dark)
        XCTAssertEqual(night.peakAltitude, 76, accuracy: 1)
        XCTAssertEqual(night.peakAzimuth, 180, accuracy: 3)
        // Highest at about 22:15 local time at the solstice: 9.8 hours of right ascension after the Sun.
        let c = HalcyonWindow.calendar(athens.timeZone).dateComponents([.hour, .minute], from: night.peak)
        XCTAssertEqual(Double(c.hour! * 60 + c.minute!), 22.25 * 60, accuracy: 15)
        XCTAssertNotNil(night.rise); XCTAssertNotNil(night.usable)
    }
    func testHiddenNearTheSunInMay() {
        XCTAssertEqual(PleiadesNight(evening: utc("2027-05-20T12:00:00Z"), place: athens).verdict, .hidden)
    }
    func testNeverDarkInSummerFarNorth() {
        let tromso = Place(id: "t", name: "Tromsø", country: "NO", latitude: 69.65, longitude: 18.96, zone: "Europe/Oslo", isCoastal: true)
        XCTAssertNil(PleiadesNight(evening: utc("2027-06-21T12:00:00Z"), place: tromso).dark)
    }
    func testNeverRisesFromAntarctica() {
        XCTAssertLessThan(Pleiades.highest(latitude: -70), 0)
    }
    func testTheMoonPassesTheClusterEveryMonthIn2027() {
        let passes = MoonPass.upcoming(from: utc("2027-01-01T00:00:00Z"), days: 120, place: athens)
        XCTAssertEqual(passes.count, 4, "\(passes.map(\.closest))")
        for p in passes { XCTAssertLessThan(p.distance, 3) }
    }
    func testCameraFrames() {
        let f = CameraFrame(focalLength: 600, sensor: .fullFrame).field
        XCTAssertEqual(f.width, 3.44, accuracy: 0.02); XCTAssertEqual(f.height, 2.29, accuracy: 0.02)
        XCTAssertEqual(CameraFrame(focalLength: 50, sensor: .fullFrame).untrackedSeconds, 10, accuracy: 0.01)
    }
    func testTheNamedStarsAreInTheField() {
        for s in Pleiades.stars { XCTAssertTrue(Pleiades.field.contains { $0.hip == s.hip }, s.id) }
        XCTAssertGreaterThan(Pleiades.field.count, 100)
    }
}

final class GuideTests: XCTestCase {
    func testGuidesMatchEnglish() {
        let en = PleiadesGuide.file("en")!
        XCTAssertEqual(en.sections.count, 11); XCTAssertEqual(en.story?.count, 8)
        for l in Languages.supported {
            guard let g = PleiadesGuide.file(l) else { continue }
            XCTAssertEqual(g.sections.map(\.id), en.sections.map(\.id), l)
            XCTAssertEqual(zip(g.sections, en.sections).map { $0.paragraphs.count == $1.paragraphs.count }, en.sections.map { _ in true }, l)
            XCTAssertEqual(Set(g.stars.keys), Set(Pleiades.stars.map(\.id)), l)
            if let s = g.story { XCTAssertEqual(s.map(\.image), en.story!.map(\.image), l) }
        }
        for l in ["en", "el", "es"] { XCTAssertEqual(PleiadesGuide.file(l)?.story?.count, 8, l) }
        XCTAssertEqual(PleiadesGuide.load(language: "el").name("Merope"), "Μερόπη")
        XCTAssertNotNil(PleiadesGuide.load(language: "fi").story)
    }
}
