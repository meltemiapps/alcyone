// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

/// The stories and advice that come with the app, one JSON file per language. They need no network.
public struct Article: Codable, Identifiable, Hashable, Sendable {
    public enum Topic: String, Codable, CaseIterable, Sendable { case myth, history, science, bird, stars, places, advice }
    public var id: Topic
    public var title: String
    public var paragraphs: [String]
}

public enum Library {
    public static func articles(language: String) -> [Article] { load(language) ?? load("en") ?? [] }
    /// nil when the language has no file of its own.
    public static func load(_ language: String) -> [Article]? {
        guard let url = Bundle.module.url(forResource: language, withExtension: "json", subdirectory: "Content"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode([Article].self, from: data)
    }
}

/// The Pleiades guide, the notes on each star and the illustrated story, one JSON file per language.
public struct PleiadesGuide: Codable, Sendable {
    public struct Section: Codable, Identifiable, Hashable, Sendable { public var id: String; public var title: String; public var paragraphs: [String] }
    public struct Beat: Codable, Identifiable, Hashable, Sendable { public var image: String; public var title: String; public var text: String; public var id: String { image } }
    public var sections: [Section]
    public var stars: [String: String]
    /// The illustrated story of Alcyone and Ceyx. Only some languages have it.
    public var story: [Beat]?
    /// Star names in this language, when they differ from the Latin ones.
    public var names: [String: String]?

    public func section(_ id: String) -> Section? { sections.first { $0.id == id } }
    public func name(_ star: String) -> String { names?[star] ?? star }

    /// The guide in a language, or in English. The story comes from English when the language has none.
    public static func load(language: String) -> PleiadesGuide {
        let en = file("en") ?? PleiadesGuide(sections: [], stars: [:], story: nil, names: nil)
        guard var g = file(language) else { return en }
        if g.story == nil { g.story = en.story }
        return g
    }
    public static func file(_ language: String) -> PleiadesGuide? {
        guard let url = Bundle.module.url(forResource: language, withExtension: "json", subdirectory: "Pleiades"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(PleiadesGuide.self, from: data)
    }
}
