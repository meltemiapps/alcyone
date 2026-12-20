// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI
import WidgetKit

struct DaysEntry: TimelineEntry {
    let date: Date
    let state: AppState
    var status: HalcyonStatus { HalcyonStatus(at: date, place: state.place) }
    var window: HalcyonWindow { HalcyonWindow.current(at: date, place: state.place) }
}

/// One entry for now and one for each of the next midnights at the chosen place. Nothing is fetched here.
struct DaysProvider: TimelineProvider {
    func placeholder(in context: Context) -> DaysEntry { DaysEntry(date: .now, state: AppState(place: PlaceCatalog.athens)) }
    func getSnapshot(in context: Context, completion: @escaping (DaysEntry) -> Void) { completion(DaysEntry(date: .now, state: AppGroup.store.load())) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<DaysEntry>) -> Void) {
        let state = AppGroup.store.load(), c = HalcyonWindow.calendar(state.place.timeZone), now = Date.now, today = c.startOfDay(for: now)
        let nights = (1...7).compactMap { c.date(byAdding: .day, value: $0, to: today) }
        completion(Timeline(entries: ([now] + nights).map { DaysEntry(date: $0, state: state) }, policy: .atEnd))
    }
}

struct DaysWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlcyoneDays", provider: DaysProvider()) { DaysWidgetView(entry: $0) }
            .configurationDisplayName("Alcyone days")
            .description("Counts the days to and through the Alcyone days.")
            #if os(watchOS)
            .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline, .accessoryCorner])
            #else
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
            #endif
    }
}

struct DaysWidgetView: View {
    let entry: DaysEntry
    @Environment(\.widgetFamily) private var family
    init(entry: DaysEntry) { self.entry = entry; Lang.shared.reload() }

    var body: some View {
        let status = entry.status, window = entry.window, title = Texts.headline(status), dates = Texts.range(window)
        Group {
            switch family {
            case .accessoryInline: Label(title, systemImage: "bird.fill")
            case .accessoryCircular: ZStack { AccessoryWidgetBackground(); DayRing(status: status).padding(2) }
            #if os(watchOS)
            case .accessoryCorner: Text(verbatim: "\(Texts.number(status))").font(.title.bold()).widgetLabel { Text(dates) }
            #endif
            case .accessoryRectangular:
                VStack(alignment: .leading) { Label(L("Alcyone days"), systemImage: "bird.fill").font(.headline).widgetAccentable(); Text(title); Text(dates).foregroundStyle(.secondary) }
                    .lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity, alignment: .leading)
            #if os(iOS)
            case .systemSmall: VStack(spacing: 6) { DayRing(status: status); Text(title).font(.caption.bold()); Text(dates).font(.caption2).foregroundStyle(Color.sunGold) }.lineLimit(1).minimumScaleFactor(0.6)
            case .systemMedium: HStack(spacing: 16) { DayRing(status: status); words(title, dates) }
            case .systemLarge:
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 16) { DayRing(status: status).frame(height: 140); words(title, dates) }
                    Divider().overlay(.white.opacity(0.3))
                    let start = window.calendar.startOfDay(for: entry.date), days = entry.state.forecast.filter { $0.day >= start }.prefix(5)
                    if days.isEmpty {
                        Label(L("Winter solstice"), systemImage: "sun.min.fill").font(.headline).foregroundStyle(Color.sunGold)
                        Text("\(Texts.longDay(window.solstice, window.timeZone)), \(Texts.time(window.solstice, window.timeZone))").font(.subheadline)
                        Text(L("Tradition counts seven days before the solstice and seven after it.")).font(.footnote).foregroundStyle(Color.soft)
                    }
                    ForEach(Array(days), id: \.day) { c in
                        let s = HalcyonScore(c, place: entry.state.place)
                        HStack { Text(Texts.weekday(c.day, window.timeZone)); Spacer(); Text(Texts.verdict(s.verdict)).foregroundStyle(Color.soft); Image(systemName: Texts.symbol(s.verdict)).foregroundStyle(s.verdict == .halcyon ? Color.sunGold : .foam); Text(verbatim: "\(s.total)").bold().frame(width: 32, alignment: .trailing) }
                            .font(.subheadline.monospacedDigit()).lineLimit(1).minimumScaleFactor(0.7)
                    }
                    Spacer(minLength: 0)
                }
            #endif
            default: Text(title)
            }
        }
        .environment(\.locale, Lang.shared.locale)
        .modifier(WidgetLook(family: family))
        .widgetURL(URL(string: "alcyone://today"))
    }

    #if os(iOS)
    private func words(_ title: String, _ dates: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            LogoView(size: 40)
            Text(title).font(.system(.title3, design: .serif).weight(.semibold))
            Text(dates).font(.subheadline.bold()).foregroundStyle(Color.sunGold)
            Text(Texts.place(entry.state.place)).font(.caption).foregroundStyle(Color.soft)
        }
        .lineLimit(1).minimumScaleFactor(0.6).frame(maxWidth: .infinity, alignment: .leading)
    }
    #endif
}

struct WidgetLook: ViewModifier {
    let family: WidgetFamily
    func body(content: Content) -> some View {
        switch family {
        case .accessoryCircular, .accessoryRectangular, .accessoryInline: content.containerBackground(.clear, for: .widget)
        #if os(watchOS)
        case .accessoryCorner: content.containerBackground(.clear, for: .widget)
        #endif
        default: content.foregroundStyle(.white).containerBackground(for: .widget) { Aegean.gradient }
        }
    }
}
