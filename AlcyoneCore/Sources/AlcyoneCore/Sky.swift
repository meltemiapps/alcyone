// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// Positions of the Sun, the Moon and the stars, worked out on the device after Jean Meeus, Astronomical Algorithms (2nd edition).
/// Good to about a tenth of a degree for the Moon and better for the rest: plenty for planning a night out.
public enum Sky {
    static let rad = Double.pi / 180
    static func norm(_ d: Double) -> Double { let x = d.truncatingRemainder(dividingBy: 360); return x < 0 ? x + 360 : x }

    public static func julianDay(_ d: Date) -> Double { d.timeIntervalSince1970 / 86400 + 2440587.5 }
    /// Julian centuries since J2000.
    static func centuries(_ d: Date) -> Double { (julianDay(d) - 2451545) / 36525 }

    /// Local sidereal time in degrees, chapter 12.
    public static func siderealTime(_ d: Date, longitude: Double) -> Double {
        let jd = julianDay(d), t = (jd - 2451545) / 36525
        return norm(280.46061837 + 360.98564736629 * (jd - 2451545) + 0.000387933 * t * t - t * t * t / 38710000 + longitude)
    }

    /// From J2000 to the equinox of the date, chapter 21.
    public static func precess(ra: Double, dec: Double, to d: Date) -> (ra: Double, dec: Double) {
        let t = centuries(d), s = 1.0 / 3600 * rad
        let zeta = (2306.2181 * t + 0.30188 * t * t + 0.017998 * t * t * t) * s
        let z = (2306.2181 * t + 1.09468 * t * t + 0.018203 * t * t * t) * s
        let theta = (2004.3109 * t - 0.42665 * t * t - 0.041833 * t * t * t) * s
        let a = ra * rad, de = dec * rad
        let A = cos(de) * sin(a + zeta), B = cos(theta) * cos(de) * cos(a + zeta) - sin(theta) * sin(de), C = sin(theta) * cos(de) * cos(a + zeta) + cos(theta) * sin(de)
        return (norm((atan2(A, B) + z) / rad), asin(max(-1, min(1, C))) / rad)
    }

    /// Altitude above the horizon and azimuth from north through east, both in degrees, for coordinates of the date.
    public static func horizontal(ra: Double, dec: Double, at d: Date, latitude: Double, longitude: Double) -> (altitude: Double, azimuth: Double) {
        let h = (siderealTime(d, longitude: longitude) - ra) * rad, de = dec * rad, la = latitude * rad
        let alt = asin(max(-1, min(1, sin(la) * sin(de) + cos(la) * cos(de) * cos(h))))
        let az = atan2(sin(h), cos(h) * sin(la) - tan(de) * cos(la)) / rad + 180
        return (alt / rad, norm(az))
    }

    /// Angle between two points of the sky, in degrees.
    public static func separation(_ a: (ra: Double, dec: Double), _ b: (ra: Double, dec: Double)) -> Double {
        let c = sin(a.dec * rad) * sin(b.dec * rad) + cos(a.dec * rad) * cos(b.dec * rad) * cos((a.ra - b.ra) * rad)
        return acos(max(-1, min(1, c))) / rad
    }

    static func obliquity(_ t: Double) -> Double { 23.439291 - 0.0130042 * t }
    static func equatorial(longitude l: Double, latitude b: Double, obliquity e: Double) -> (ra: Double, dec: Double) {
        let l = l * rad, b = b * rad, e = e * rad
        let ra = atan2(sin(l) * cos(e) - tan(b) * sin(e), cos(l)), dec = asin(sin(b) * cos(e) + cos(b) * sin(e) * sin(l))
        return (norm(ra / rad), dec / rad)
    }

    /// The Sun, chapter 25, low accuracy (about 0.01°).
    public static func sun(_ d: Date) -> (ra: Double, dec: Double, longitude: Double) {
        let t = centuries(d)
        let l0 = 280.46646 + 36000.76983 * t + 0.0003032 * t * t, m = (357.52911 + 35999.05029 * t - 0.0001537 * t * t) * rad
        let c = (1.914602 - 0.004817 * t) * sin(m) + (0.019993 - 0.000101 * t) * sin(2 * m) + 0.000289 * sin(3 * m)
        let omega = (125.04 - 1934.136 * t) * rad, lambda = norm(l0 + c - 0.00569 - 0.00478 * sin(omega))
        let q = equatorial(longitude: lambda, latitude: 0, obliquity: obliquity(t) + 0.00256 * cos(omega))
        return (q.ra, q.dec, lambda)
    }

    // Chapter 47: multiples of D, M, M′ and F, then the sine terms for longitude and the cosine terms for distance.
    private static let moonLR: [(Double, Double, Double, Double, Double, Double)] = [
        (0, 0, 1, 0, 6288774, -20905355), (2, 0, -1, 0, 1274027, -3699111), (2, 0, 0, 0, 658314, -2955968), (0, 0, 2, 0, 213618, -569925),
        (0, 1, 0, 0, -185116, 48888), (0, 0, 0, 2, -114332, -3149), (2, 0, -2, 0, 58793, 246158), (2, -1, -1, 0, 57066, -152138),
        (2, 0, 1, 0, 53322, -170733), (2, -1, 0, 0, 45758, -204586), (0, 1, -1, 0, -40923, -129620), (1, 0, 0, 0, -34720, 108743),
        (0, 1, 1, 0, -30383, 104755), (2, 0, 0, -2, 15327, 10321), (0, 0, 1, 2, -12528, 0), (0, 0, 1, -2, 10980, 79661),
        (4, 0, -1, 0, 10675, -34782), (0, 0, 3, 0, 10034, -23210), (4, 0, -2, 0, 8548, -21636), (2, 1, -1, 0, -7888, 24208),
        (2, 1, 0, 0, -6766, 30824), (1, 0, -1, 0, -5163, -8379), (1, 1, 0, 0, 4987, -16675), (2, -1, 1, 0, 4036, -12831),
        (2, 0, 2, 0, 3994, -10445), (4, 0, 0, 0, 3861, -11650), (2, 0, -3, 0, 3665, 14403), (0, 1, -2, 0, -2689, -7003),
        (2, 0, -1, 2, -2602, 0), (2, -1, -2, 0, 2390, 10056), (1, 0, 1, 0, -2348, 6322), (2, -2, 0, 0, 2236, -9884)]
    private static let moonB: [(Double, Double, Double, Double, Double)] = [
        (0, 0, 0, 1, 5128122), (0, 0, 1, 1, 280602), (0, 0, 1, -1, 277693), (2, 0, 0, -1, 173237), (2, 0, -1, 1, 55413),
        (2, 0, -1, -1, 46271), (2, 0, 0, 1, 32573), (0, 0, 2, 1, 17198), (2, 0, 1, -1, 9266), (0, 0, 2, -1, 8822),
        (2, -1, 0, -1, 8216), (2, 0, -2, -1, 4324), (2, 0, 1, 1, 4200), (2, 1, 0, -1, -3359), (2, -1, -1, 1, 2463),
        (2, -1, 0, 1, 2211), (2, -1, -1, -1, 2065), (0, 1, -1, -1, -1870), (4, 0, -1, -1, 1828), (0, 1, 0, 1, -1794)]

    /// Geocentric ecliptic longitude and latitude in degrees and distance in kilometres.
    public static func moonEcliptic(_ d: Date) -> (longitude: Double, latitude: Double, distance: Double) {
        let t = centuries(d)
        let lp = norm(218.3164477 + 481267.88123421 * t - 0.0015786 * t * t)
        let dd = norm(297.8501921 + 445267.1114034 * t - 0.0018819 * t * t) * rad
        let m = norm(357.5291092 + 35999.0502909 * t) * rad
        let mp = norm(134.9633964 + 477198.8675055 * t + 0.0087414 * t * t) * rad
        let f = norm(93.2720950 + 483202.0175233 * t - 0.0036539 * t * t) * rad
        let e = 1 - 0.002516 * t - 0.0000074 * t * t
        let a1 = (119.75 + 131.849 * t) * rad, a2 = (53.09 + 479264.290 * t) * rad, a3 = (313.45 + 481266.484 * t) * rad
        var sl = 0.0, sr = 0.0, sb = 0.0
        for (cd, cm, cmp, cf, l, r) in moonLR {
            let arg = cd * dd + cm * m + cmp * mp + cf * f, k = pow(e, abs(cm))
            sl += l * k * sin(arg); sr += r * k * cos(arg)
        }
        for (cd, cm, cmp, cf, b) in moonB { sb += b * pow(e, abs(cm)) * sin(cd * dd + cm * m + cmp * mp + cf * f) }
        sl += 3958 * sin(a1) + 1962 * sin(lp * rad - f) + 318 * sin(a2)
        sb += -2235 * sin(lp * rad) + 382 * sin(a3) + 175 * sin(a1 - f) + 175 * sin(a1 + f) + 127 * sin(lp * rad - mp) - 115 * sin(lp * rad + mp)
        return (norm(lp + sl / 1e6), sb / 1e6, 385000.56 + sr / 1000)
    }

    /// The Moon seen from a place on the Earth, chapter 40: parallax moves it by up to a degree.
    public static func moon(_ d: Date, latitude: Double, longitude: Double) -> (ra: Double, dec: Double, distance: Double) {
        let ec = moonEcliptic(d), g = equatorial(longitude: ec.longitude, latitude: ec.latitude, obliquity: obliquity(centuries(d)))
        let p = asin(6378.14 / ec.distance), u = atan(0.99664719 * tan(latitude * rad)), rs = 0.99664719 * sin(u), rc = cos(u)
        let h = (siderealTime(d, longitude: longitude) - g.ra) * rad, de = g.dec * rad
        let da = atan2(-rc * sin(p) * sin(h), cos(de) - rc * sin(p) * cos(h))
        let dec = atan2((sin(de) - rs * sin(p)) * cos(da), cos(de) - rc * sin(p) * cos(h))
        return (norm(g.ra + da / rad), dec / rad, ec.distance)
    }
    public static func moonGeocentric(_ d: Date) -> (ra: Double, dec: Double) {
        let ec = moonEcliptic(d); return equatorial(longitude: ec.longitude, latitude: ec.latitude, obliquity: obliquity(centuries(d)))
    }

    /// The lit part of the Moon, 0 to 1, chapter 48, and whether it is growing.
    public static func moonPhase(_ d: Date) -> (illuminated: Double, waxing: Bool) {
        let ec = moonEcliptic(d), s = sun(d)
        let psi = acos(max(-1, min(1, cos(ec.latitude * rad) * cos((ec.longitude - s.longitude) * rad))))
        let i = atan2(149_597_870 * sin(psi), ec.distance - 149_597_870 * cos(psi))
        return ((1 + cos(i)) / 2, norm(ec.longitude - s.longitude) < 180)
    }
}
