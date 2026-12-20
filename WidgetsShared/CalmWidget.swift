// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI
import WidgetKit

/// Today's calm score, from the forecast or from what the person entered.
struct CalmWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AlcyoneCalm", provider: DaysProvider()) { CalmWidgetView(entry: $0) }
            .configurationDisplayName("Calm score")
            .description("How close today is to an Alcyone day.")
            #if os(watchOS)
            .supportedFamilies([.accessoryCircular, .accessoryRectangular])
            #else
            .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryRectangular])
            #endif
    }
}

struct CalmWidgetView: View {
    let entry: DaysEntry
    @Environment(\.widgetFamily) private var family
    init(entry: DaysEntry) { self.entry = entry; Lang.shared.reload() }
    var body: some View {
        Group {
            if let c = entry.state.conditions(on: entry.date) {
                let s = HalcyonScore(c, place: entry.state.place)
                switch family {
                case .accessoryCircular: Gauge(value: Double(s.total), in: 0...100) { Image(systemName: "wind") } currentValueLabel: { Text(verbatim: "\(s.total)") }.gaugeStyle(.accessoryCircular)
                case .accessoryRectangular:
                    VStack(alignment: .leading) { Label(Texts.verdict(s.verdict), systemImage: Texts.symbol(s.verdict)).font(.headline).widgetAccentable(); Text(Texts.value(.wind, c)); ProgressView(value: Double(s.total), total: 100) }.lineLimit(1).minimumScaleFactor(0.7)
                default: VStack(spacing: 6) { ScoreArc(score: s); Text(Texts.verdict(s.verdict)).font(.caption.bold()).lineLimit(1).minimumScaleFactor(0.6) }
                }
            } else if family == .accessoryCircular { ZStack { AccessoryWidgetBackground(); Image(systemName: "wind").font(.title2) } }
            else { VStack(spacing: 8) { Image(systemName: "wind").font(.title2); Text(L("Check today’s conditions")).font(.caption.bold()).multilineTextAlignment(.center) } }
        }
        .modifier(WidgetLook(family: family)).widgetURL(URL(string: "alcyone://conditions"))
    }
}
