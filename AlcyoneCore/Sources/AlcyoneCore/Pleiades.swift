// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// The Pleiades, Messier 45, the star cluster in Taurus whose brightest star is Alcyone.
public enum Pleiades {
    /// Alcyone, η Tauri, J2000. The chart and the planner aim here.
    public static let centre = (ra: 56.87110, dec: 24.10524)

    /// The nine named stars: the seven sisters and their parents. Positions, magnitudes and types from Hipparcos.
    public struct Star: Identifiable, Hashable, Sendable {
        public let id: String          // the usual Latin name, also the key of its texts
        public let greek: String
        public let designation: String
        public let hip: Int
        public let ra, dec, magnitude: Double
        public let spectrum: String
    }
    public static let stars: [Star] = [
        Star(id: "Alcyone", greek: "Αλκυόνη", designation: "η Tau · 25 Tau", hip: 17702, ra: 56.87110, dec: 24.10524, magnitude: 2.85, spectrum: "B7 III"),
        Star(id: "Atlas", greek: "Άτλας", designation: "27 Tau", hip: 17847, ra: 57.29055, dec: 24.05352, magnitude: 3.62, spectrum: "B8 III"),
        Star(id: "Electra", greek: "Ηλέκτρα", designation: "17 Tau", hip: 17499, ra: 56.21885, dec: 24.11345, magnitude: 3.72, spectrum: "B6 III"),
        Star(id: "Maia", greek: "Μαία", designation: "20 Tau", hip: 17573, ra: 56.45664, dec: 24.36786, magnitude: 3.87, spectrum: "B8 III"),
        Star(id: "Merope", greek: "Μερόπη", designation: "23 Tau", hip: 17608, ra: 56.58150, dec: 23.94846, magnitude: 4.14, spectrum: "B6 IV"),
        Star(id: "Taygeta", greek: "Ταϋγέτη", designation: "19 Tau", hip: 17531, ra: 56.30201, dec: 24.46738, magnitude: 4.30, spectrum: "B6 V"),
        Star(id: "Pleione", greek: "Πληιόνη", designation: "28 Tau · BU Tau", hip: 17851, ra: 57.29668, dec: 24.13683, magnitude: 5.05, spectrum: "B7 IVe"),
        Star(id: "Celaeno", greek: "Κελαινώ", designation: "16 Tau", hip: 17489, ra: 56.20084, dec: 24.28958, magnitude: 5.45, spectrum: "B7 IV"),
        Star(id: "Asterope", greek: "Αστερόπη", designation: "21 Tau", hip: 17579, ra: 56.47693, dec: 24.55462, magnitude: 5.76, spectrum: "B8 V"),
    ]
    public static func star(hip: Int) -> Star? { stars.first { $0.hip == hip } }

    /// Reflection nebulae: blue starlight on dust that the cluster is passing through.
    public struct Nebula: Identifiable, Sendable { public let id: String; public let ra, dec, radius: Double }
    public static let nebulae = [Nebula(id: "NGC 1435", ra: 56.55, dec: 23.80, radius: 0.22),   // Merope Nebula, Tempel 1859
                                 Nebula(id: "NGC 1432", ra: 56.45, dec: 24.38, radius: 0.15),   // Maia Nebula
                                 Nebula(id: "Electra", ra: 56.22, dec: 24.11, radius: 0.09),
                                 Nebula(id: "Alcyone", ra: 56.87, dec: 24.10, radius: 0.10)]

    /// Bright stars to find the cluster by: follow Orion's Belt to Aldebaran, then on to the Pleiades. Hipparcos.
    public struct Guide: Identifiable, Sendable { public let id: String; public let ra, dec, magnitude, bv: Double }
    public static let guides = [
        Guide(id: "Aldebaran", ra: 68.98000, dec: 16.50976, magnitude: 0.87, bv: 1.54), Guide(id: "Elnath", ra: 81.57291, dec: 28.60787, magnitude: 1.65, bv: -0.13),
        Guide(id: "ζ Tau", ra: 84.41118, dec: 21.14259, magnitude: 2.97, bv: -0.15), Guide(id: "γ Tau", ra: 64.94806, dec: 15.62770, magnitude: 3.65, bv: 0.98),
        Guide(id: "δ Tau", ra: 65.73345, dec: 17.54258, magnitude: 3.77, bv: 0.98), Guide(id: "ε Tau", ra: 67.15389, dec: 19.18052, magnitude: 3.53, bv: 1.01),
        Guide(id: "θ Tau", ra: 67.16531, dec: 15.87095, magnitude: 3.40, bv: 0.18), Guide(id: "λ Tau", ra: 60.17009, dec: 12.49038, magnitude: 3.41, bv: -0.10),
        Guide(id: "Alnitak", ra: 85.18969, dec: -1.94258, magnitude: 1.74, bv: -0.20), Guide(id: "Alnilam", ra: 84.05339, dec: -1.20192, magnitude: 1.69, bv: -0.18),
        Guide(id: "Mintaka", ra: 83.00167, dec: -0.29909, magnitude: 2.25, bv: -0.18), Guide(id: "Betelgeuse", ra: 88.79287, dec: 7.40704, magnitude: 0.45, bv: 1.50),
        Guide(id: "Bellatrix", ra: 81.28278, dec: 6.34973, magnitude: 1.64, bv: -0.22), Guide(id: "Rigel", ra: 78.63446, dec: -8.20164, magnitude: 0.18, bv: -0.03),
        Guide(id: "Saiph", ra: 86.93912, dec: -9.66960, magnitude: 2.07, bv: -0.17), Guide(id: "Capella", ra: 79.17207, dec: 45.99903, magnitude: 0.08, bv: 0.80),
        Guide(id: "Mirfak", ra: 51.08062, dec: 49.86124, magnitude: 1.79, bv: 0.48), Guide(id: "Algol", ra: 47.04221, dec: 40.95565, magnitude: 2.09, bv: 0.00),
        Guide(id: "Hamal", ra: 31.79286, dec: 23.46278, magnitude: 2.01, bv: 1.15), Guide(id: "ο Tau", ra: 51.20349, dec: 9.02907, magnitude: 3.61, bv: 0.89),
        Guide(id: "ξ Tau", ra: 51.79217, dec: 9.73277, magnitude: 3.73, bv: -0.08), Guide(id: "Alcyone", ra: 56.87110, dec: 24.10524, magnitude: 2.85, bv: -0.09)]
    /// Lines of the finder chart, by guide id.
    public static let figure = [["Mintaka", "Alnilam", "Alnitak"], ["Betelgeuse", "Bellatrix"], ["Rigel", "Saiph"],
                                ["Elnath", "ε Tau", "δ Tau", "γ Tau", "θ Tau", "Aldebaran", "ζ Tau"], ["γ Tau", "λ Tau", "ξ Tau", "ο Tau"]]

    /// Where the cluster stands now, from a place.
    public static func position(at d: Date, latitude: Double, longitude: Double) -> (altitude: Double, azimuth: Double) {
        let p = Sky.precess(ra: centre.ra, dec: centre.dec, to: d)
        return Sky.horizontal(ra: p.ra, dec: p.dec, at: d, latitude: latitude, longitude: longitude)
    }
    /// The highest the cluster ever climbs from a latitude. Below zero it never rises there.
    public static func highest(latitude: Double) -> Double { 90 - abs(latitude - centre.dec) }
}

/// One night of Pleiades watching, from noon to noon, in five minute steps.
public struct PleiadesNight: Sendable {
    public enum Verdict: String, Sendable { case excellent, good, moonlit, twilight, hidden }
    public struct Span: Sendable, Equatable { public let start, end: Date; public var length: TimeInterval { end.timeIntervalSince(start) } }

    public let place: Place
    /// The dark of the night: the Sun 18° or more below the horizon. nil in summer far north, when it never gets that dark.
    public let dark: Span?
    public let rise, set: Date?
    /// When the cluster is highest during the dark, or during the night when there is no full dark.
    public let peak: Date
    public let peakAltitude: Double
    public let peakAzimuth: Double
    /// Dark, the cluster 30° up or more (20° where it never gets that high) and the Moon down: the time for faint dust.
    public let best: Span?
    /// Dark and the cluster high enough, Moon or no Moon.
    public let usable: Span?
    public let moonLit: Double
    public let moonWaxing: Bool
    /// Degrees from Alcyone to the Moon at the peak.
    public let moonDistance: Double
    public let moonUpAtPeak: Bool

    public var verdict: Verdict {
        if usable == nil && (dark != nil || peakAltitude < 10) { return .hidden }
        if dark == nil { return .twilight }
        if let b = best, b.length >= 2 * 3600 { return .excellent }
        if best != nil || moonLit < 0.25 { return .good }
        return .moonlit
    }

    public init(evening day: Date, place: Place) {
        self.place = place
        let cal = HalcyonWindow.calendar(place.timeZone)
        let noon = cal.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
        let la = place.latitude, lo = place.longitude, step: TimeInterval = 300, n = 288
        let enough = min(30, max(10, Pleiades.highest(latitude: la) - 10))
        var times: [Date] = [], sun: [Double] = [], cluster: [(Double, Double)] = [], moon: [Double] = []
        for i in 0...n {
            let t = noon + Double(i) * step; times.append(t)
            let s = Sky.sun(t); sun.append(Sky.horizontal(ra: s.ra, dec: s.dec, at: t, latitude: la, longitude: lo).altitude)
            cluster.append(Pleiades.position(at: t, latitude: la, longitude: lo))
            let m = Sky.moon(t, latitude: la, longitude: lo); moon.append(Sky.horizontal(ra: m.ra, dec: m.dec, at: t, latitude: la, longitude: lo).altitude)
        }
        func spans(_ ok: (Int) -> Bool) -> [Span] {
            var out: [Span] = [], start: Int?
            for i in 0...n {
                if ok(i), start == nil { start = i }
                if (!ok(i) || i == n), let s = start { out.append(Span(start: times[s], end: times[ok(i) ? i : i - 1])); start = nil }
            }
            return out.filter { $0.length > 0 }
        }
        let longest = { (s: [Span]) in s.max { $0.length < $1.length } }
        let fullDark = longest(spans { sun[$0] <= -18 }); dark = fullDark
        let night = fullDark == nil ? { (i: Int) in sun[i] <= -6 } : { (i: Int) in sun[i] <= -18 }
        let crossing = { (up: Bool) -> Date? in
            (1...n).first { up ? cluster[$0 - 1].0 < -0.57 && cluster[$0].0 >= -0.57 : cluster[$0 - 1].0 >= -0.57 && cluster[$0].0 < -0.57 }.map { times[$0] }
        }
        rise = crossing(true); set = crossing(false)
        let hasDark = fullDark != nil
        let nightIdx = (0...n).filter(night)
        let top = (nightIdx.isEmpty ? Array(0...n) : nightIdx).max { cluster[$0].0 < cluster[$1].0 } ?? n / 2
        peak = times[top]; peakAltitude = cluster[top].0; peakAzimuth = cluster[top].1
        usable = longest(spans { night($0) && cluster[$0].0 >= enough && hasDark })
        best = longest(spans { night($0) && cluster[$0].0 >= enough && moon[$0] < -0.5 && hasDark })
        let at = times[top], ph = Sky.moonPhase(at); moonLit = ph.illuminated; moonWaxing = ph.waxing
        let m = Sky.moon(at, latitude: la, longitude: lo), p = Sky.precess(ra: Pleiades.centre.ra, dec: Pleiades.centre.dec, to: at)
        moonDistance = Sky.separation((m.ra, m.dec), p); moonUpAtPeak = moon[top] > -0.5
    }
}

/// Times when the Moon passes close to the cluster. From 2023 to 2029 it passes in front of it every month somewhere on Earth.
public struct MoonPass: Sendable, Identifiable {
    public var id: Date { closest }
    public let closest: Date
    /// Degrees from Alcyone as seen from the place.
    public let distance: Double
    public let lit: Double
    /// Whether it can be watched from the place: Moon and cluster up, the sky at least in nautical twilight.
    public let visible: Bool

    public static func upcoming(from start: Date, days: Int = 120, place: Place) -> [MoonPass] {
        let c = Pleiades.centre
        var out: [MoonPass] = [], t = start, last: Date?
        let end = start + Double(days) * 86400
        while t < end {
            let g = Sky.moonGeocentric(t), p = Sky.precess(ra: c.ra, dec: c.dec, to: t), sep = Sky.separation(g, p)
            if sep > 15 { t += 6 * 3600; continue }                  // far away: the Moon moves about 13° a day
            if sep < 3, last.map({ t.timeIntervalSince($0) > 5 * 86400 }) ?? true {
                // Find the closest moment as seen from the place, minute by minute over a day.
                var bestT = t, bestD = 180.0
                var u = t - 12 * 3600
                while u < t + 12 * 3600 {
                    let m = Sky.moon(u, latitude: place.latitude, longitude: place.longitude), q = Sky.precess(ra: c.ra, dec: c.dec, to: u), d = Sky.separation((m.ra, m.dec), q)
                    if d < bestD { bestD = d; bestT = u }
                    u += 600
                }
                let m = Sky.moon(bestT, latitude: place.latitude, longitude: place.longitude), s = Sky.sun(bestT)
                let up = Sky.horizontal(ra: m.ra, dec: m.dec, at: bestT, latitude: place.latitude, longitude: place.longitude).altitude > 5
                let darkish = Sky.horizontal(ra: s.ra, dec: s.dec, at: bestT, latitude: place.latitude, longitude: place.longitude).altitude < -12
                out.append(MoonPass(closest: bestT, distance: bestD, lit: Sky.moonPhase(bestT).illuminated, visible: up && darkish))
                last = t; t += 20 * 86400; continue
            }
            t += 3600
        }
        return out
    }
}

/// Angle of view of a camera, for the frames on the chart.
public struct CameraFrame: Hashable, Sendable {
    public var focalLength: Double
    public var sensor: Sensor
    public enum Sensor: String, CaseIterable, Sendable {
        case fullFrame, apsc, microFourThirds, phone
        public var size: (width: Double, height: Double) {
            switch self { case .fullFrame: (36, 24); case .apsc: (23.5, 15.6); case .microFourThirds: (17.3, 13); case .phone: (9.8, 7.3) }
        }
    }
    public init(focalLength: Double, sensor: Sensor) { self.focalLength = focalLength; self.sensor = sensor }
    /// Width and height of the view in degrees.
    public var field: (width: Double, height: Double) {
        let s = sensor.size, a = { (x: Double) in 2 * atan(x / 2 / focalLength) / Sky.rad }
        return (a(s.width), a(s.height))
    }
    /// The longest exposure without a tracking mount before stars trail, by the rule of 500.
    public var untrackedSeconds: Double { 500 / (focalLength * 36 / sensor.size.width) }
}
