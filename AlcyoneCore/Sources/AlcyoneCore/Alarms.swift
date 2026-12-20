// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

public enum AlarmSound: String, Codable, CaseIterable, Sendable { case kingfisher, waves, system, silent }

public struct HalcyonAlarm: Codable, Hashable, Identifiable, Sendable {
    public enum Moment: String, Codable, CaseIterable, Sendable { case firstDay, everyDay, solstice, lastDay, fairDay }
    public var id = UUID()
    public var moment: Moment
    /// Minutes after midnight at the place.
    public var minutes: Int
    /// Days before the moment, 0 for the day itself.
    public var leadDays = 0
    public var sound = AlarmSound.kingfisher
    /// nil follows the place chosen in the app.
    public var placeID: String?
    public var isOn = true

    public init(id: UUID = UUID(), moment: Moment, minutes: Int = 9 * 60, leadDays: Int = 0, sound: AlarmSound = .kingfisher, placeID: String? = nil, isOn: Bool = true) {
        self.id = id; self.moment = moment; self.minutes = minutes; self.leadDays = leadDays; self.sound = sound; self.placeID = placeID; self.isOn = isOn
    }
}

/// Hours when nothing rings. An alarm inside them waits until they end.
public struct QuietHours: Codable, Hashable, Sendable {
    public var isOn = false
    public var start = 22 * 60, end = 8 * 60        // minutes after midnight
    public init(isOn: Bool = false, start: Int = 22 * 60, end: Int = 8 * 60) { self.isOn = isOn; self.start = start; self.end = end }

    public func contains(_ minutes: Int) -> Bool {
        guard isOn, start != end else { return false }
        return start < end ? (start..<end).contains(minutes) : minutes >= start || minutes < end
    }
}

public struct PlannedAlarm: Equatable, Sendable {
    public let id: String
    public let alarm: HalcyonAlarm
    public let place: Place
    public let date: Date
    /// The Alcyone day the alarm is about.
    public let day: Date
    public init(id: String, alarm: HalcyonAlarm, place: Place, date: Date, day: Date) { self.id = id; self.alarm = alarm; self.place = place; self.date = date; self.day = day }
}

public enum AlarmPlanner {
    /// iOS keeps at most 64 pending notifications per app.
    public static let limit = 60

    /// Every alarm that will ring from now on: for this year's days and, once they are over, the next ones.
    public static func plan(_ state: AppState, now: Date) -> [PlannedAlarm] {
        var out: [PlannedAlarm] = []
        for alarm in state.alarms where alarm.isOn {
            let place = alarm.placeID.flatMap(PlaceCatalog.place) ?? state.place
            let calendar = HalcyonWindow.calendar(place.timeZone)
            let year = calendar.component(.year, from: now)
            let windows = (year - 1...year + 1).map { HalcyonWindow(year: $0, place: place) }
            let days: [Date] = switch alarm.moment {
            case .firstDay: windows.map(\.start)
            case .solstice: windows.map { $0.day(0) }
            case .lastDay: windows.map(\.lastDay)
            case .everyDay: windows.flatMap(\.days)
            case .fairDay: place.id == state.place.id ? state.forecast.filter { HalcyonScore($0, place: place).verdict == .halcyon }.map(\.day) : []
            }
            for day in days {
                guard let morning = calendar.date(byAdding: .day, value: -alarm.leadDays, to: day),
                      let date = ring(on: morning, minutes: alarm.minutes, quiet: state.quiet, calendar: calendar), date > now else { continue }
                out.append(PlannedAlarm(id: "\(alarm.id.uuidString)@\(Int(day.timeIntervalSince1970))", alarm: alarm, place: place, date: date, day: day))
            }
        }
        return Array(out.sorted { $0.date < $1.date }.prefix(limit))
    }

    static func ring(on day: Date, minutes: Int, quiet: QuietHours, calendar: Calendar) -> Date? {
        var day = day, m = minutes
        if quiet.contains(m) {
            // Quiet hours that began in the evening end the next morning.
            if quiet.start > quiet.end && m >= quiet.start { day = calendar.date(byAdding: .day, value: 1, to: day) ?? day }
            m = quiet.end
        }
        return calendar.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: day)
    }
}
