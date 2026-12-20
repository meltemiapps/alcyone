// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// The only network request in the app: the public forecast of the Norwegian Meteorological Institute (CC BY 4.0).
/// It is off until the person turns it on, goes straight to api.met.no and carries only a rounded position.
public struct ForecastClient: Sendable {
    public static let host = "api.met.no"
    public enum Failure: Error, Equatable { case badResponse(Int), unreadable }

    private let fetch: @Sendable (URLRequest) async throws -> (Data, Int)
    public init(fetch: @escaping @Sendable (URLRequest) async throws -> (Data, Int) = Self.direct) { self.fetch = fetch }

    /// No cookies, no cache on disk and no credentials.
    public static let direct: @Sendable (URLRequest) async throws -> (Data, Int) = { request in
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        return (data, (response as? HTTPURLResponse)?.statusCode ?? 0)
    }

    public static func request(for place: Place) -> URLRequest {
        var c = URLComponents()
        c.scheme = "https"; c.host = host; c.path = "/weatherapi/locationforecast/2.0/compact"
        let round = { (v: Double) in String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), v) }
        c.queryItems = [URLQueryItem(name: "lat", value: round(place.latitude)), URLQueryItem(name: "lon", value: round(place.longitude))]
        var r = URLRequest(url: c.url!, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        r.setValue("AlcyoneApp/1.0 https://www.meltemiapps.co.uk", forHTTPHeaderField: "User-Agent")     // MET Norway asks apps to name themselves
        r.httpShouldHandleCookies = false
        return r
    }

    public func days(for place: Place) async throws -> [DayConditions] {
        let (data, status) = try await fetch(Self.request(for: place))
        guard (200..<300).contains(status) else { throw Failure.badResponse(status) }
        return try Self.parse(data, place: place)
    }

    private struct Reply: Decodable {
        struct Properties: Decodable { var timeseries: [Step] }
        struct Step: Decodable { var time: Date; var data: Values }
        struct Values: Decodable { var instant: Instant }
        struct Instant: Decodable { var details: Details }
        struct Details: Decodable {
            var air_pressure_at_sea_level: Double?, air_temperature: Double?, cloud_area_fraction: Double?, wind_speed: Double?
        }
        var properties: Properties
    }

    /// Wind, cloud and pressure are averages of the daytime hours; temperatures are the extremes of the whole day.
    public static func parse(_ data: Data, place: Place) throws -> [DayConditions] {
        let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601
        guard let reply = try? decoder.decode(Reply.self, from: data) else { throw Failure.unreadable }
        let calendar = HalcyonWindow.calendar(place.timeZone)
        return Dictionary(grouping: reply.properties.timeseries) { calendar.startOfDay(for: $0.time) }.compactMap { day, steps in
            let light = steps.filter { (8...20).contains(calendar.component(.hour, from: $0.time)) }
            func mean(_ key: KeyPath<Reply.Details, Double?>) -> Double? {
                let v = light.compactMap { $0.data.instant.details[keyPath: key] }
                return v.isEmpty ? nil : v.reduce(0, +) / Double(v.count)
            }
            let temperatures = steps.compactMap(\.data.instant.details.air_temperature)
            // A day that has only its last hours left, or is too far away, would give a wrong picture.
            guard light.count >= 2, let high = temperatures.max(), let low = temperatures.min(), let wind = mean(\.wind_speed),
                  let cloud = mean(\.cloud_area_fraction), let pressure = mean(\.air_pressure_at_sea_level) else { return nil }
            return DayConditions(day: day, maxTemperature: high, minTemperature: low, windKnots: wind * 1.943844, cloudOktas: cloud * 0.08, pressure: pressure)
        }
        .sorted { $0.day < $1.day }
    }
}
