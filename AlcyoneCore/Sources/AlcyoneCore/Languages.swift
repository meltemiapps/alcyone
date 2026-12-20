// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import Foundation

public enum Languages {
    /// English and Greek first, then the rest by code.
    public static let supported = ["en", "el", "be", "bg", "bs", "ca", "cs", "da", "de", "es", "et", "fi", "fr", "ga", "hr", "hu", "is", "it", "lt", "lv",
                                   "mk", "mt", "nb", "nl", "pl", "pt-PT", "ro", "ru", "sk", "sl", "sq", "sr", "sv", "tr", "uk"]

    /// The first of the device's languages that the app has. When it has none, the fallback: English, or Greek if the person chose that.
    public static func resolve(preferred: [String], fallback: String = "en") -> String {
        for p in preferred {
            switch Locale.Language(identifier: p).languageCode?.identifier ?? p {
            case "pt": return "pt-PT"
            case "no", "nn", "nb": return "nb"
            case let base where supported.contains(base): return base
            default: continue
            }
        }
        return fallback == "el" ? "el" : "en"
    }
}
