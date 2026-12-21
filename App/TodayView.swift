// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

struct TodayView: View {
    var go: (Section) -> Void
    @Environment(Model.self) private var model
    @Environment(\.dynamicTypeSize) private var type
    @State private var choosesPlace = false
    @State private var activity = DaysActivityController()

    var body: some View {
        TimelineView(.everyMinute) { context in
            let now = UserDefaults.standard.string(forKey: "now") == nil ? context.date : Model.now
            let place = model.state.place, window = HalcyonWindow.current(at: now, place: place), status = HalcyonStatus(at: now, place: place)
            Page(title: "Αλκυόνη • Alcyone") {
                Button { choosesPlace = true } label: { Label("\(Texts.place(place))\(place.country.isEmpty ? "" : ", \(Lang.shared.country(place.country))")", systemImage: "mappin.and.ellipse") }
                    .buttonStyle(GlassButtonStyle()).accessibilityIdentifier("choose-place")
                hero(status, window)
                facts(window, place, now)
                if let c = model.state.conditions(on: now) {
                    let score = HalcyonScore(c, place: place)
                    Button { go(.conditions) } label: {
                        HStack(spacing: 16) {
                            ScoreArc(score: score).frame(width: 76, height: 76)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(Texts.verdict(score.verdict)).font(.headline)
                                Text(Texts.advice(score.verdict)).font(.subheadline).foregroundStyle(Color.soft).multilineTextAlignment(.leading)
                            }
                        }
                        .glassCard()
                    }
                    .buttonStyle(.plain)
                } else {
                    Button { go(.conditions) } label: { Label(L("Check today’s conditions"), systemImage: "wind") }.buttonStyle(GlassButtonStyle())
                }
                pleiades(place, now)
                if activity.isAvailable {
                    Button { activity.toggle(window: window, status: status, place: Texts.place(place)) } label: {
                        Label(activity.isRunning ? L("Remove from Lock Screen") : L("Follow on Lock Screen"), systemImage: "lock.iphone")
                    }
                    .buttonStyle(GlassButtonStyle()).accessibilityIdentifier("live-activity")
                }
            }
        }
        .sheet(isPresented: $choosesPlace) { PlacePicker() }
    }

    private func pleiades(_ place: Place, _ now: Date) -> some View {
        let n = PleiadesNight(evening: now.addingTimeInterval(now.isLateNight(in: place.timeZone) ? -86400 : 0), place: place)
        return NavigationLink { PleiadesView() } label: {
            HStack(spacing: 14) {
                Image(systemName: SkyTexts.symbol(n.verdict)).font(.title2).foregroundStyle(Color.sunGold).frame(width: 36)
                VStack(alignment: .leading, spacing: 3) {
                    Text(L("The Pleiades tonight")).font(.headline)
                    Text(SkyTexts.verdict(n.verdict)).font(.subheadline).foregroundStyle(Color.soft).multilineTextAlignment(.leading)
                    if n.verdict != .hidden, let b = n.best ?? n.usable {
                        Text(L("Best for photos: \(SkyTexts.span(b, place.timeZone))")).font(.subheadline.weight(.semibold)).foregroundStyle(Color.foam)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.forward").foregroundStyle(Color.soft)
            }
            .glassCard()
        }
        .buttonStyle(.plain).accessibilityIdentifier("pleiades-tonight")
    }

    private func hero(_ status: HalcyonStatus, _ window: HalcyonWindow) -> some View {
        let stack = type.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 16)) : AnyLayout(HStackLayout(spacing: 18))
        return stack {
            DayRing(status: status).frame(width: 148, height: 148)
            VStack(alignment: .leading, spacing: 8) {
                LogoView(size: 54)
                Text(Texts.headline(status)).font(.system(.title2, design: .serif).weight(.semibold)).accessibilityIdentifier("headline")
                Text(Texts.range(window)).font(.headline).foregroundStyle(Color.sunGold)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .glassCard()
    }

    private func facts(_ w: HalcyonWindow, _ place: Place, _ now: Date) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label { VStack(alignment: .leading) { Text(L("Winter solstice")).font(.headline); Text("\(Texts.longDay(w.solstice, w.timeZone)), \(Texts.time(w.solstice, w.timeZone))").foregroundStyle(Color.soft) } }
                icon: { Image(systemName: "sun.min.fill").foregroundStyle(Color.sunGold) }
            Text(L("Tradition counts seven days before the solstice and seven after it.")).font(.subheadline).foregroundStyle(Color.soft)
            Divider().overlay(.white.opacity(0.3))
            switch place.region {
            case .heartland:
                Text(L("In Athens, calm and mild days like these come about 13 times a winter, between 15 December and 15 February.")).font(.subheadline)
                if ClimateSeason.contains(now, place: place) { Label(L("That season is open now."), systemImage: "checkmark.seal.fill").font(.subheadline.weight(.semibold)).foregroundStyle(Color.sunGold) }
            case .mediterranean: Text(L("The legend belongs to the Greek seas. Calm winter days also visit other Mediterranean shores, but not on fixed dates.")).font(.subheadline)
            case .elsewhere: Text(L("Here the dates follow the legend and the Sun, not the local climate.")).font(.subheadline)
            }
        }
        .glassCard()
    }
}

struct PlacePicker: View {
    @Environment(Model.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var location = LocationService()

    private var groups: [(String, [Place])] {
        let lang = Lang.shared
        return PlaceCatalog.countries.map { (lang.country($0), $0) }.sorted { $0.0.compare($1.0, locale: lang.locale) == .orderedAscending }.compactMap { name, code in
            let all = PlaceCatalog.all.filter { $0.country == code }
            let hits = search.isEmpty || name.localizedStandardContains(search) ? all : all.filter { $0.name.localizedStandardContains(search) || ($0.greekName ?? "").localizedStandardContains(search) }
            return hits.isEmpty ? nil : (name, hits)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if search.isEmpty {
                    SwiftUI.Section {
                        Button { location.find() } label: {
                            HStack { Label(L("Use my location"), systemImage: "location.fill"); Spacer(); if location.status == .searching { ProgressView() } }
                        }
                        .accessibilityIdentifier("use-location")
                    } footer: {
                        Text(location.status == .denied ? L("Location is off for this app. You can turn it on in the Settings app, or pick a place below.")
                             : location.status == .failed ? L("Your location was not found. Pick a place below.")
                             : L("Read once, rounded to about a kilometre and kept on this device."))
                    }
                }
                ForEach(groups, id: \.0) { name, places in
                    SwiftUI.Section(name) {
                        ForEach(places) { p in
                            Button { pick(p) } label: {
                                HStack { Text(Texts.place(p)); Spacer(); if p.id == model.state.place.id { Image(systemName: "checkmark") } }
                            }
                            .accessibilityIdentifier("place-\(p.id)")
                        }
                    }
                }
            }
            .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always), prompt: Text(L("Country or place")))
            .navigationTitle(Text(L("Choose a place"))).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(L("Close")) { dismiss() }.accessibilityIdentifier("close") } }
            .onChange(of: location.found) { _, p in if let p { pick(p) } }
        }
        .presentationBackground(.regularMaterial)
    }
    private func pick(_ p: Place) { model.change { $0.move(to: p) }; dismiss(); Task { await model.refreshForecast(force: true) } }
}
