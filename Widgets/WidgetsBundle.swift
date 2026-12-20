// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import ActivityKit
import SwiftUI
import WidgetKit

@main struct AlcyoneWidgets: WidgetBundle {
    var body: some Widget { DaysWidget(); CalmWidget(); DaysLiveActivity() }
}

struct DaysLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DaysActivityAttributes.self) { context in
            LockScreenDays(place: context.attributes.place, state: context.state)
        } dynamicIsland: { context in
            let s = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { LogoView(size: 44) }
                DynamicIslandExpandedRegion(.trailing) { Countdown(state: s).font(.title2.bold()).frame(maxWidth: 150, alignment: .trailing) }
                DynamicIslandExpandedRegion(.bottom) { Bar(state: s) }
            } compactLeading: { Image(systemName: "bird.fill").foregroundStyle(Color.sunGold) }
            compactTrailing: { Countdown(state: s).font(.caption.bold()).frame(maxWidth: 64) }
            minimal: { Image(systemName: "bird.fill").foregroundStyle(Color.sunGold) }
            .widgetURL(URL(string: "alcyone://today")).keylineTint(.sunGold)
        }
    }
}

private struct Countdown: View {
    let state: DaysActivityAttributes.ContentState
    var body: some View { Text(state.until, style: .relative).monospacedDigit().multilineTextAlignment(.trailing).lineLimit(1).minimumScaleFactor(0.6) }
}
private struct Bar: View {
    let state: DaysActivityAttributes.ContentState
    var body: some View { ProgressView(timerInterval: state.from...max(state.until, state.from + 1), countsDown: false, label: { EmptyView() }, currentValueLabel: { EmptyView() }).tint(.sunGold) }
}

private struct LockScreenDays: View {
    let place: String
    let state: DaysActivityAttributes.ContentState
    init(place: String, state: DaysActivityAttributes.ContentState) { self.place = place; self.state = state; Lang.shared.reload() }
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                LogoView(size: 48)
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.isDuring ? L("The Alcyone days are here") : L("The Alcyone days are coming")).font(.headline)
                    Text(place).font(.subheadline).foregroundStyle(Color.soft)
                }
                Spacer()
                Countdown(state: state).font(.title3.bold()).frame(maxWidth: 120, alignment: .trailing)
            }
            Bar(state: state)
        }
        .environment(\.locale, Lang.shared.locale)
        .foregroundStyle(.white).padding(16).background(Aegean.gradient).activityBackgroundTint(.aegean).activitySystemActionForegroundColor(.white)
    }
}
