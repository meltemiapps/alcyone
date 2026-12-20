// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

public enum Hemisphere: String, Codable, Sendable { case northern, southern }

/// The moment of the winter solstice, after Jean Meeus, Astronomical Algorithms, chapter 27. Good to about a minute between 1000 and 3000.
public enum Solstice {
    private static let terms: [(Double, Double, Double)] = [
        (485, 324.96, 1934.136), (203, 337.23, 32964.467), (199, 342.08, 20.186), (182, 27.85, 445267.112), (156, 73.14, 45036.886),
        (136, 171.52, 22518.443), (77, 222.54, 65928.934), (74, 296.72, 3034.906), (70, 243.58, 9037.513), (58, 119.81, 33718.147),
        (52, 297.17, 150.678), (50, 21.02, 2281.226), (45, 247.54, 29929.562), (44, 325.15, 31555.956), (29, 60.93, 4443.417),
        (18, 155.12, 67555.328), (17, 288.79, 4562.452), (16, 198.04, 62894.029), (14, 199.76, 31436.921), (12, 95.39, 14577.848),
        (12, 287.11, 31931.756), (12, 320.81, 34777.259), (9, 227.73, 1222.114), (8, 15.45, 16859.074)]

    public static func winter(year: Int, hemisphere: Hemisphere = .northern) -> Date {
        let y = (Double(year) - 2000) / 1000
        let mean = hemisphere == .northern
            ? 2451900.05952 + y * (365242.74049 + y * (-0.06223 + y * (-0.00823 + y * 0.00032)))
            : 2451716.56767 + y * (365241.62603 + y * (0.00325 + y * (0.00888 - y * 0.00030)))
        let t = (mean - 2451545) / 36525, rad = Double.pi / 180
        let w = (35999.373 * t - 2.47) * rad
        let speed = 1 + 0.0334 * cos(w) + 0.0007 * cos(2 * w)
        let sum = terms.reduce(0) { $0 + $1.0 * cos(($1.1 + $1.2 * t) * rad) }
        let julian = mean + 0.00001 * sum / speed
        let clockDifference = 69.0                     // seconds between dynamical time and UTC in the 2020s
        return Date(timeIntervalSince1970: (julian - 2440587.5) * 86400 - clockDifference)
    }
}
