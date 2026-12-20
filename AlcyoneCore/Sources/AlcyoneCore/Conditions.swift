// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// One day's weather, from a forecast or typed in by the person.
public struct DayConditions: Codable, Hashable, Sendable {
    public var day: Date
    public var maxTemperature: Double      // °C
    public var minTemperature: Double      // °C
    public var windKnots: Double
    public var cloudOktas: Double          // 0 clear to 8 overcast
    public var pressure: Double            // hPa at sea level

    public init(day: Date, maxTemperature: Double, minTemperature: Double, windKnots: Double, cloudOktas: Double, pressure: Double) {
        self.day = day; self.maxTemperature = maxTemperature; self.minTemperature = minTemperature
        self.windKnots = windKnots; self.cloudOktas = cloudOktas; self.pressure = pressure
    }
    /// 0 to 12 on the Beaufort scale.
    public var beaufort: Int { [1, 4, 7, 11, 17, 22, 28, 34, 41, 48, 56, 64].firstIndex { windKnots < $0 } ?? 12 }
}

/// What counts as an Alcyone day. Wind and cloud are the published limits for Athens. Temperatures are the published limits up to 38°N;
/// further north they fall by half a degree per degree of latitude. That easing is this app's own estimate, not a published rule.
public struct HalcyonCriteria: Equatable, Sendable {
    public let maxTemperature: Double, minTemperature: Double
    public let windKnots = 6.0, cloudOktas = 3.2, pressure = 1020.0
    public let isCoastal: Bool
    public let isAdjusted: Bool

    public init(place: Place) {
        let ease = min(8, max(0, (abs(place.latitude) - 38) * 0.5))
        maxTemperature = 12 - ease; minTemperature = 4 - ease
        isCoastal = place.isCoastal; isAdjusted = ease > 0
    }
}

public struct HalcyonScore: Equatable, Sendable {
    public enum Factor: String, CaseIterable, Sendable { case wind, sky, warmth, pressure }
    public enum Verdict: String, Sendable { case halcyon, nearly, unsettled }

    /// 0 to 1 for each factor.
    public let parts: [Factor: Double]
    public let total: Int
    public let verdict: Verdict

    public init(_ c: DayConditions, place: Place) {
        let k = HalcyonCriteria(place: place)
        func fall(_ v: Double, _ good: Double, _ bad: Double) -> Double { min(1, max(0, (bad - v) / (bad - good))) }
        let parts: [Factor: Double] = [
            .wind: fall(c.windKnots, k.windKnots, 22), .sky: fall(c.cloudOktas, k.cloudOktas, 8),
            .warmth: min(fall(-c.maxTemperature, -k.maxTemperature, -(k.maxTemperature - 10)), fall(-c.minTemperature, -k.minTemperature, -(k.minTemperature - 8))),
            .pressure: fall(-c.pressure, -k.pressure, -1000)]
        // By the sea the wind decides more, because it makes the waves.
        let weights: [Factor: Double] = k.isCoastal ? [.wind: 45, .sky: 25, .warmth: 15, .pressure: 15] : [.wind: 35, .sky: 30, .warmth: 20, .pressure: 15]
        let sum = weights.reduce(0) { $0 + $1.value * (parts[$1.key] ?? 0) }
        self.parts = parts; total = Int(sum.rounded())
        // Pressure is not part of the published definition, so it never decides the verdict.
        let meets = c.windKnots <= k.windKnots && c.cloudOktas <= k.cloudOktas && c.maxTemperature >= k.maxTemperature && c.minTemperature >= k.minTemperature
        verdict = meets ? .halcyon : total >= 70 ? .nearly : .unsettled
    }
}
