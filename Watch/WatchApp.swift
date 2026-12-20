// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

@main
struct AlcyoneWatchApp: App {
    @State private var model = Model(ownsAlarms: false)
    @State private var page = UserDefaults.standard.string(forKey: "page") ?? "today"
    var body: some Scene {
        WindowGroup {
            let state = model.state, now = Model.now, status = HalcyonStatus(at: now, place: state.place), window = HalcyonWindow.current(at: now, place: state.place)
            TabView(selection: $page) {
                VStack(spacing: 4) {
                    DayRing(status: status)
                    Text(Texts.headline(status)).font(.headline)
                    Text(Texts.range(window)).font(.caption).foregroundStyle(Color.sunGold)
                    Text(Texts.place(state.place)).font(.caption2).foregroundStyle(Color.soft)
                }
                .lineLimit(1).minimumScaleFactor(0.6).watchPage("today")
                Group {
                    if let c = state.conditions(on: now) {
                        let s = HalcyonScore(c, place: state.place)
                        VStack(spacing: 4) { ScoreArc(score: s); Text(Texts.verdict(s.verdict)).font(.headline); Text(Texts.value(.wind, c)).font(.caption).foregroundStyle(Color.soft) }.lineLimit(1).minimumScaleFactor(0.6)
                    } else { VStack(spacing: 10) { Image(systemName: "wind").font(.largeTitle); Text(L("Enter today’s conditions on your iPhone.")).font(.footnote).multilineTextAlignment(.center) } }
                }
                .watchPage("conditions")
                VStack(spacing: 8) {
                    Image(systemName: "alarm.fill").font(.title2).foregroundStyle(Color.sunGold)
                    if let next = AlarmPlanner.plan(state, now: now).first {
                        Text(L("Next alarm")).font(.caption).foregroundStyle(Color.soft)
                        Text(Texts.longDay(next.date, next.place.timeZone)).font(.headline).multilineTextAlignment(.center)
                        Text(Texts.time(next.date, next.place.timeZone)).font(.title2.bold())
                    } else { Text(L("Set alarms on your iPhone.")).font(.footnote).multilineTextAlignment(.center) }
                }
                .watchPage("alarms")
                ScrollView {
                    let story = Library.articles(language: Lang.shared.code).first
                    VStack(alignment: .leading, spacing: 8) {
                        HStack { LogoView(size: 36); Text(story?.title ?? "").font(.headline) }
                        ForEach(story?.paragraphs ?? [], id: \.self) { Text($0).font(.footnote) }
                    }
                }
                .watchPage("story")
            }
            .tabViewStyle(.verticalPage)
            .environment(\.locale, Lang.shared.locale)
            .task { model.start() }
        }
    }
}

private extension View {
    func watchPage(_ tag: String) -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity).foregroundStyle(.white).containerBackground(for: .tabView) { Aegean.gradient }.tag(tag)
    }
}
