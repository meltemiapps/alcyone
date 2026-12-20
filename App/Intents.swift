// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import AppIntents

struct NextAlcyoneDaysIntent: AppIntent {
    static let title: LocalizedStringResource = "When are the Alcyone days?"
    static let description = IntentDescription("Tells you the dates of the next Alcyone days at your place.")

    @MainActor func perform() async throws -> some IntentResult & ProvidesDialog {
        Lang.shared.reload()
        let place = AppGroup.store.load().place, w = HalcyonWindow.current(at: .now, place: place)
        return .result(dialog: "\(Texts.headline(HalcyonStatus(at: .now, place: place))). \(Texts.range(w)), \(Texts.place(place)).")
    }
}

struct AlcyoneShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: NextAlcyoneDaysIntent(), phrases: ["When are the days of \(.applicationName)", "Ask \(.applicationName) for the next days"],
                    shortTitle: "Alcyone days", systemImageName: "bird.fill")
    }
}
