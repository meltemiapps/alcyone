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
