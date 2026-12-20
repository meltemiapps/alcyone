// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

@main
struct AlcyoneApp: App {
    @State private var model = Model(ownsAlarms: true)
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            RootView().environment(model).environment(\.locale, Lang.shared.locale)
                .preferredColorScheme(.dark).tint(.sunGold)
                .task { model.start() }
                .onChange(of: phase, initial: true) { _, new in
                    guard new == .active else { return }
                    Lang.shared.reload(); model.replan()
                    Task { await model.notifier.refresh(); await model.refreshForecast() }
                }
        }
    }
}

enum Section: String, CaseIterable, Identifiable {
    case today, conditions, alarms, stories, settings
    var id: Self { self }
    @MainActor var title: String {
        switch self { case .today: L("Today"); case .conditions: L("Conditions"); case .alarms: L("Alarms"); case .stories: L("Stories"); case .settings: L("Settings") }
    }
    var symbol: String {
        switch self { case .today: "sun.horizon.fill"; case .conditions: "wind"; case .alarms: "alarm.fill"; case .stories: "book.fill"; case .settings: "gearshape.fill" }
    }
}

/// Tabs on iPhone and in narrow iPad windows, a sidebar everywhere else.
struct RootView: View {
    @Environment(Model.self) private var model
    @Environment(\.horizontalSizeClass) private var width
    @State private var section: Section? = .today

    var body: some View {
        Group {
            if width == .regular {
                NavigationSplitView {
                    List(Section.allCases, selection: $section) { s in
                        Label(s.title, systemImage: s.symbol).foregroundStyle(section == s ? Color.abyss : .white).tag(s).accessibilityIdentifier("go-\(s.rawValue)")
                    }
                    .navigationTitle(Text(verbatim: "Αλκυόνη"))
                    .safeAreaInset(edge: .bottom) { LogoView(size: 96).padding() }
                } detail: {
                    NavigationStack { page(section ?? .today) }.id(section)
                }
            } else {
                TabView(selection: $section) {
                    ForEach(Section.allCases) { s in
                        NavigationStack { page(s) }.tabItem { Label(s.title, systemImage: s.symbol) }.tag(Optional(s))
                    }
                }
            }
        }
        .alert(L("Your changes could not be saved."), isPresented: .constant(model.saveFailed)) { Button(L("Try again")) { model.retrySave() } }
        .onOpenURL { url in if url.scheme == "alcyone", let s = url.host().flatMap(Section.init) { section = s } }
        .sensoryFeedback(.selection, trigger: section) { _, _ in model.state.haptics }
    }

    @ViewBuilder private func page(_ s: Section) -> some View {
        switch s {
        case .today: TodayView(go: { section = $0 })
        case .conditions: ConditionsView()
        case .alarms: AlarmsView()
        case .stories: StoriesView()
        case .settings: SettingsView()
        }
    }
}

/// A scrolling column of glass cards over the water.
struct Page<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(spacing: 16) { content }.padding(.horizontal, 16).padding(.vertical, 12).frame(maxWidth: 760).frame(maxWidth: .infinity)
        }
        .foregroundStyle(.white)
        .background { AegeanBackground() }
        .navigationTitle(Text(verbatim: title)).navigationBarTitleDisplayMode(.inline)
    }
}
