// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import XCTest

/// Checks the finished app bundle, as it would be shipped. These tests run inside the app.
final class AppBundleTests: XCTestCase {
    private func strings(_ language: String, _ table: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: table, withExtension: "strings", subdirectory: nil, localization: language), "\(table) is missing in \(language)")
        return try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String])
    }
    private func specifiers(_ s: String) -> [String] {
        s.matches(of: /%(?:\d+\$)?(lld|@|%)/).map { String($0.output.1) }.filter { $0 != "%" }.sorted()
    }

    func testEveryLanguageIsInTheApp() {
        let found = Set(Bundle.main.localizations).subtracting(["Base"])
        XCTAssertEqual(found, Set(Languages.supported))
        XCTAssertEqual(Languages.supported.prefix(2), ["en", "el"])
    }

    func testEveryTextIsTranslatedWithTheSamePlaceholders() throws {
        let keys = Set(try strings("el", "Localizable").keys)
        XCTAssertGreaterThan(keys.count, 100)
        for language in Languages.supported {
            let table = try strings(language, "Localizable")
            XCTAssertEqual(Set(table.keys), keys, language)
            for (key, value) in table {
                XCTAssertFalse(value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(language): \(key)")
                XCTAssertEqual(specifiers(value), specifiers(key), "\(language): \(key)")
            }
        }
    }

    func testTranslationsAreNotEnglish() throws {
        let english = try strings("en", "Localizable")
        for language in Languages.supported where language != "en" {
            let same = try strings(language, "Localizable").filter { english[$0.key] == $0.value }
            XCTAssertLessThan(same.count, 8, "\(language) repeats English: \(same.keys.sorted())")
        }
    }

    func testPermissionTextInEveryLanguage() throws {
        XCTAssertNotNil(Bundle.main.object(forInfoDictionaryKey: "NSUserNotificationsUsageDescription"))
        for language in Languages.supported {
            let text = try XCTUnwrap(strings(language, "InfoPlist")["NSLocationWhenInUseUsageDescription"], language)
            XCTAssertGreaterThan(text.count, 40, language)
        }
    }

    func testTheShippedAppKeepsItsPrivacyPromises() {
        let report = PrivacyAudit.audit(bundle: Bundle.main.bundleURL)
        XCTAssertEqual(report.findings, [])
        XCTAssertTrue(report.passes)
        let info = Bundle.main.infoDictionary ?? [:]
        // No tracking prompt, no background activity, no exception to secure connections, one location permission only.
        for key in ["NSUserTrackingUsageDescription", "UIBackgroundModes", "NSAppTransportSecurity", "NSLocationAlwaysAndWhenInUseUsageDescription"] { XCTAssertNil(info[key], key) }
    }

    func testSoundsAndExtensionsAreInTheApp() {
        for s in ["kingfisher", "waves"] { XCTAssertNotNil(Bundle.main.url(forResource: s, withExtension: "wav"), s) }
        XCTAssertTrue(FileManager.default.fileExists(atPath: Bundle.main.bundleURL.appending(path: "PlugIns/AlcyoneWidgets.appex").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: Bundle.main.bundleURL.appending(path: "Watch/AlcyoneWatch.app/PlugIns/AlcyoneWatchWidgets.appex").path))
    }
}
