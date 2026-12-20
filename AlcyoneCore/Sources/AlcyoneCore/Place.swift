// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

public struct Place: Codable, Hashable, Identifiable, Sendable {
    /// How closely a country is tied to the Alcyone days.
    public enum Region: String, Sendable { case heartland, mediterranean, elsewhere }

    public var id: String
    public var name: String
    public var greekName: String?
    public var country: String
    public var latitude: Double
    public var longitude: Double
    public var zone: String
    public var isCoastal: Bool

    public init(id: String, name: String, greekName: String? = nil, country: String, latitude: Double, longitude: Double, zone: String, isCoastal: Bool) {
        self.id = id; self.name = name; self.greekName = greekName; self.country = country
        self.latitude = latitude; self.longitude = longitude; self.zone = zone; self.isCoastal = isCoastal
    }

    public var timeZone: TimeZone { TimeZone(identifier: zone) ?? .gmt }
    public var hemisphere: Hemisphere { latitude < 0 ? .southern : .northern }
    public var region: Region {
        if ["GR", "CY"].contains(country) { return .heartland }
        return ["AL", "BA", "ES", "FR", "HR", "IT", "MC", "ME", "MT", "PT", "SI", "TR"].contains(country) ? .mediterranean : .elsewhere
    }
    public func title(language: String) -> String { language == "el" ? greekName ?? name : name }

    /// Kilometres along the Earth's surface.
    public func distance(latitude la: Double, longitude lo: Double) -> Double {
        let r = Double.pi / 180, a = pow(sin((la - latitude) * r / 2), 2) + cos(latitude * r) * cos(la * r) * pow(sin((lo - longitude) * r / 2), 2)
        return 12742 * asin(min(1, sqrt(a)))
    }

    public static let currentID = "here"
    /// The position from the device, rounded to about a kilometre. Country and coast come from the nearest place in the list.
    public static func here(latitude: Double, longitude: Double, zone: TimeZone = .current) -> Place {
        let la = (latitude * 100).rounded() / 100, lo = (longitude * 100).rounded() / 100
        let near = PlaceCatalog.nearest(latitude: la, longitude: lo), close = near.distance(latitude: la, longitude: lo)
        return Place(id: currentID, name: near.name, greekName: near.greekName, country: close < 600 ? near.country : "",
                     latitude: la, longitude: lo, zone: zone.identifier, isCoastal: close < 40 && near.isCoastal)
    }
}

public enum PlaceCatalog {
    public static let all: [Place] = {
        guard let url = Bundle.module.url(forResource: "places", withExtension: "json"), let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Place].self, from: data), !list.isEmpty else { return [athens] }
        return list
    }()
    public static let athens = Place(id: "athens", name: "Athens", greekName: "Αθήνα", country: "GR", latitude: 37.97, longitude: 23.72, zone: "Europe/Athens", isCoastal: true)
    public static var countries: [String] { Array(Set(all.map(\.country))).sorted() }
    public static func place(_ id: String) -> Place? { all.first { $0.id == id } }
    public static func nearest(latitude: Double, longitude: Double) -> Place {
        all.min { $0.distance(latitude: latitude, longitude: longitude) < $1.distance(latitude: latitude, longitude: longitude) } ?? athens
    }
    /// The first place to show: the capital of the device's region, or Athens.
    public static func initial(region: String?) -> Place { all.first { $0.country == region } ?? athens }
}
