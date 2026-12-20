// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// Everything the app remembers. It stays on the person's own devices.
public struct AppState: Codable, Equatable, Sendable {
    public var place: Place
    public var alarms: [HalcyonAlarm] = []
    public var quiet = QuietHours()
    public var usesForecast = false
    public var forecast: [DayConditions] = []
    public var forecastDate: Date?
    /// What the person saw outside, typed in by hand.
    public var observation: DayConditions?
    public var haptics = true

    public init(place: Place = PlaceCatalog.initial(region: Locale.current.region?.identifier)) { self.place = place }

    /// The conditions for a day: what the person saw comes before the forecast.
    public func conditions(on date: Date) -> DayConditions? {
        let c = HalcyonWindow.calendar(place.timeZone)
        if let o = observation, c.isDate(o.day, inSameDayAs: date) { return o }
        return forecast.first { c.isDate($0.day, inSameDayAs: date) }
    }
    /// Weather belongs to a place, so a new place starts without any.
    public mutating func move(to new: Place) {
        guard new != place else { return }
        place = new; forecast = []; forecastDate = nil; observation = nil
    }
}

/// One JSON file in the App Group folder, read by the app and its widgets.
public struct Store: Sendable {
    public let folder: URL
    public init(folder: URL) { self.folder = folder }
    private var file: URL { folder.appending(path: "state.json") }

    public func load() -> AppState {
        guard let data = try? Data(contentsOf: file) else { return AppState() }
        if let state = try? JSONDecoder().decode(AppState.self, from: data) { return state }
        // Keep an unreadable file next to the new one instead of overwriting it.
        let kept = folder.appending(path: "state-unreadable.json")
        try? FileManager.default.removeItem(at: kept)
        try? FileManager.default.copyItem(at: file, to: kept)
        return AppState()
    }
    public func save(_ state: AppState) throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        #if os(macOS)
        try JSONEncoder().encode(state).write(to: file, options: .atomic)
        #else
        // Widgets on the Lock Screen read this file while the phone is locked.
        try JSONEncoder().encode(state).write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #endif
    }
}
