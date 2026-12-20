// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import Foundation

/// Words for the values in AlcyoneCore.
@MainActor enum Texts {
    private static func style(_ zone: TimeZone, _ s: Date.FormatStyle) -> Date.FormatStyle { var s = s.locale(Lang.shared.locale); s.timeZone = zone; return s }
    static func day(_ d: Date, _ zone: TimeZone) -> String { d.formatted(style(zone, .dateTime.day().month(.abbreviated))) }
    static func longDay(_ d: Date, _ zone: TimeZone) -> String { d.formatted(style(zone, .dateTime.weekday(.wide).day().month(.wide))) }
    static func weekday(_ d: Date, _ zone: TimeZone) -> String { d.formatted(style(zone, .dateTime.weekday(.abbreviated))) }
    static func time(_ d: Date, _ zone: TimeZone) -> String { d.formatted(style(zone, .dateTime.hour().minute())) }
    static func range(_ w: HalcyonWindow) -> String { "\(day(w.start, w.timeZone)) – \(day(w.lastDay, w.timeZone))" }
    static func place(_ p: Place) -> String { p.title(language: Lang.shared.code) }

    static func headline(_ s: HalcyonStatus) -> String {
        switch s {
        case .before(let n): L("Days to go: \(n)")
        case .during(let d): L("Day \(d) of \(HalcyonWindow.length)")
        }
    }
    static func number(_ s: HalcyonStatus) -> Int { switch s { case .before(let n): n; case .during(let d): d } }

    static func verdict(_ v: HalcyonScore.Verdict) -> String {
        switch v { case .halcyon: L("An Alcyone day"); case .nearly: L("Nearly calm"); case .unsettled: L("Unsettled") }
    }
    static func advice(_ v: HalcyonScore.Verdict) -> String {
        switch v {
        case .halcyon: L("Light wind, open sky and mild air. A good day for the coast or a walk.")
        case .nearly: L("Close, but something is still missing. Choose a sheltered, sunny spot.")
        case .unsettled: L("Alcyone is still waiting. Keep away from exposed shores and open water.")
        }
    }
    static func factor(_ f: HalcyonScore.Factor) -> String {
        switch f { case .wind: L("Wind"); case .sky: L("Sky"); case .warmth: L("Warmth"); case .pressure: L("Pressure") }
    }
    static func symbol(_ f: HalcyonScore.Factor) -> String { switch f { case .wind: "wind"; case .sky: "cloud.sun.fill"; case .warmth: "thermometer.medium"; case .pressure: "barometer" } }
    static func symbol(_ v: HalcyonScore.Verdict) -> String { switch v { case .halcyon: "sun.max.fill"; case .nearly: "cloud.sun.fill"; case .unsettled: "wind" } }

    static func degrees(_ v: Double) -> String { Measurement(value: v, unit: UnitTemperature.celsius).formatted(.measurement(width: .abbreviated, usage: .weather, numberFormatStyle: .number.precision(.fractionLength(0))).locale(Lang.shared.locale)) }
    static func value(_ f: HalcyonScore.Factor, _ c: DayConditions) -> String {
        switch f {
        case .wind: L("\(c.beaufort) Beaufort")
        case .sky: (1 - c.cloudOktas / 8).formatted(.percent.precision(.fractionLength(0)).locale(Lang.shared.locale))
        case .warmth: "\(degrees(c.minTemperature)) / \(degrees(c.maxTemperature))"
        case .pressure: "\(Int(c.pressure.rounded())) hPa"
        }
    }

    static func moment(_ m: HalcyonAlarm.Moment) -> String {
        switch m {
        case .firstDay: L("First Alcyone day"); case .everyDay: L("Every Alcyone day"); case .solstice: L("Winter solstice")
        case .lastDay: L("Last Alcyone day"); case .fairDay: L("Calm day in the forecast")
        }
    }
    static func sound(_ s: AlarmSound) -> String {
        switch s { case .kingfisher: L("Kingfisher"); case .waves: L("Waves"); case .system: L("System sound"); case .silent: L("Silent") }
    }
    static func alarmBody(_ p: PlannedAlarm) -> String {
        "\(longDay(p.day, p.place.timeZone)) · \(place(p.place))"
    }
    static func clock(_ minutes: Int) -> String {
        let base = HalcyonWindow.calendar(.gmt).startOfDay(for: Date(timeIntervalSince1970: 0))
        return time(base + Double(minutes) * 60, .gmt)
    }
}
