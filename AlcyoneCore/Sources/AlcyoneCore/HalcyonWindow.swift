// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// The Alcyone days of tradition: seven days before the winter solstice, the day itself and seven days after it,
/// counted in the calendar of the chosen place.
public struct HalcyonWindow: Equatable, Sendable {
    public static let reach = 7
    public static let length = 2 * reach + 1

    public let solstice: Date
    public let timeZone: TimeZone
    public var calendar: Calendar { Self.calendar(timeZone) }

    public static func calendar(_ zone: TimeZone) -> Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = zone; return c }

    public init(year: Int, place: Place) {
        solstice = Solstice.winter(year: year, hemisphere: place.hemisphere)
        timeZone = place.timeZone
    }

    /// Midnight at the start of a day, -7 for the first one, 0 for the solstice and 7 for the last one.
    public func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: solstice)) ?? solstice
    }
    public var start: Date { day(-Self.reach) }
    public var lastDay: Date { day(Self.reach) }
    /// Midnight after the last day.
    public var end: Date { day(Self.reach + 1) }
    public var days: [Date] { (-Self.reach...Self.reach).map(day) }
    public func contains(_ date: Date) -> Bool { date >= start && date < end }

    /// The window that is open now, or else the next one.
    public static func current(at now: Date, place: Place) -> HalcyonWindow {
        let year = calendar(place.timeZone).component(.year, from: now)
        for y in (year - 1)...(year + 1) {
            let w = HalcyonWindow(year: y, place: place)
            if now < w.end { return w }
        }
        return HalcyonWindow(year: year + 2, place: place)
    }
}

public enum HalcyonStatus: Equatable, Sendable {
    /// Whole calendar days until the first day.
    case before(daysLeft: Int)
    /// 1 for the first day, 8 for the solstice and 15 for the last day.
    case during(day: Int)

    public init(at now: Date, place: Place) {
        let w = HalcyonWindow.current(at: now, place: place), c = w.calendar
        let n = c.dateComponents([.day], from: c.startOfDay(for: now), to: w.start).day ?? 0
        self = n > 0 ? .before(daysLeft: n) : .during(day: 1 - n)
    }
}

/// When calm, mild winter days were counted in Athens: 15 December to 15 February
/// (Prezerakos and Katsanos 2025, National Observatory of Athens data for 1970 to 2024).
public enum ClimateSeason {
    public static let averageDaysPerYear = 12.75
    public static let quietestYear = 3, busiestYear = 36

    public static func contains(_ date: Date, place: Place) -> Bool {
        guard place.region == .heartland else { return false }
        let p = HalcyonWindow.calendar(place.timeZone).dateComponents([.month, .day], from: date)
        guard let m = p.month, let d = p.day else { return false }
        return (m == 12 && d >= 15) || m == 1 || (m == 2 && d <= 15)
    }
}
