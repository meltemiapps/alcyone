// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

struct ConditionsView: View {
    @Environment(Model.self) private var model
    @State private var entersByHand = false

    var body: some View {
        let state = model.state, place = state.place, now = Model.now
        Page(title: L("Conditions")) {
            if let c = state.conditions(on: now) { today(c, place) }
            else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(L("How calm is it today?")).font(.system(.title2, design: .serif).weight(.semibold))
                    Text(L("Enter what you see outside, or turn on the forecast. The score is worked out on this device.")).foregroundStyle(Color.soft)
                }
                .glassCard()
            }
            Button { entersByHand = true } label: { Label(L("Enter by hand"), systemImage: "slider.horizontal.3") }
                .buttonStyle(GlassButtonStyle(prominent: true)).accessibilityIdentifier("enter-by-hand")
            forecast(state, place, now)
            criteria(place)
        }
        .sheet(isPresented: $entersByHand) { ObservationEditor(start: state.conditions(on: now)) }
    }

    private func today(_ c: DayConditions, _ place: Place) -> some View {
        let score = HalcyonScore(c, place: place)
        return VStack(spacing: 14) {
            HStack(spacing: 16) {
                ScoreArc(score: score).frame(width: 104, height: 104).accessibilityIdentifier("score")
                VStack(alignment: .leading, spacing: 4) {
                    Text(Texts.verdict(score.verdict)).font(.system(.title2, design: .serif).weight(.semibold))
                    Text(Texts.advice(score.verdict)).font(.subheadline).foregroundStyle(Color.soft)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            ForEach(HalcyonScore.Factor.allCases, id: \.self) { f in
                VStack(spacing: 4) {
                    HStack { Label(Texts.factor(f), systemImage: Texts.symbol(f)); Spacer(); Text(Texts.value(f, c)).monospacedDigit().foregroundStyle(Color.soft) }.font(.subheadline)
                    ProgressView(value: score.parts[f] ?? 0).tint((score.parts[f] ?? 0) >= 1 ? .sunGold : .foam).accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .glassCard()
    }

    @ViewBuilder private func forecast(_ state: AppState, _ place: Place, _ now: Date) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: Binding(get: { state.usesForecast }, set: { on in
                model.change { $0.usesForecast = on; if !on { $0.forecast = []; $0.forecastDate = nil } }
                Task { await model.refreshForecast(force: true) }
            })) { Text(L("Weather forecast")).font(.headline) }
            .accessibilityIdentifier("forecast-toggle")
            Text(L("Off by default. When on, this device asks MET Norway directly, sending the place rounded to about a kilometre. MET Norway also sees your IP address, as with any website.")).font(.footnote).foregroundStyle(Color.soft)
            if model.forecastStatus == .loading { ProgressView().tint(.white) }
            if model.forecastStatus == .failed {
                HStack { Text(L("The forecast did not arrive.")).font(.subheadline); Spacer(); Button(L("Try again")) { Task { await model.refreshForecast(force: true) } } }
            }
            let start = HalcyonWindow.calendar(place.timeZone).startOfDay(for: now)
            ForEach(state.forecast.filter { $0.day >= start }, id: \.day) { c in
                let s = HalcyonScore(c, place: place)
                HStack(spacing: 10) {
                    Text("\(Texts.weekday(c.day, place.timeZone)) \(Texts.day(c.day, place.timeZone))").frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: Texts.symbol(s.verdict)).foregroundStyle(s.verdict == .halcyon ? Color.sunGold : .foam).accessibilityLabel(Texts.verdict(s.verdict))
                    Text("\(Texts.value(.wind, c)) · \(Texts.degrees(c.maxTemperature))").foregroundStyle(Color.soft).minimumScaleFactor(0.7)
                    Text(verbatim: "\(s.total)").bold().frame(width: 36, alignment: .trailing)
                }
                .font(.subheadline.monospacedDigit()).lineLimit(1).accessibilityElement(children: .combine)
            }
            if !state.forecast.isEmpty { Link(L("Data from MET Norway, CC BY 4.0"), destination: URL(string: "https://www.met.no/en")!).font(.footnote) }
        }
        .glassCard()
    }

    private func criteria(_ place: Place) -> some View {
        let k = HalcyonCriteria(place: place)
        return VStack(alignment: .leading, spacing: 8) {
            Text(L("What counts as an Alcyone day")).font(.headline)
            Group {
                Label(L("Wind up to 2 Beaufort"), systemImage: "wind")
                Label(L("At least 60% open sky"), systemImage: "cloud.sun.fill")
                Label(L("Highest at least \(Texts.degrees(k.maxTemperature)), lowest at least \(Texts.degrees(k.minTemperature))"), systemImage: "thermometer.medium")
            }
            .font(.subheadline)
            Text(L("The limits come from a 2025 study of 54 winters in Athens.")).font(.footnote).foregroundStyle(Color.soft)
            if k.isAdjusted { Text(L("North of Athens the app lowers the temperatures with latitude. That is our own estimate.")).font(.footnote).foregroundStyle(Color.soft) }
            if k.isCoastal { Text(L("By the sea, wind counts for more in the score.")).font(.footnote).foregroundStyle(Color.soft) }
        }
        .glassCard()
    }
}

struct ObservationEditor: View {
    @Environment(Model.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var c: DayConditions
    @State private var force: Double

    private static let knots: [Double] = [0, 2, 5, 9, 14, 19, 25, 31, 37]
    init(start: DayConditions?) {
        let s = start ?? DayConditions(day: .now, maxTemperature: 14, minTemperature: 7, windKnots: 5, cloudOktas: 2, pressure: 1022)
        _c = State(initialValue: s); _force = State(initialValue: Double(min(8, s.beaufort)))
    }
    var body: some View {
        NavigationStack {
            Form {
                row(.wind, $force, 0...8, 1)
                row(.sky, $c.cloudOktas, 0...8, 1)
                SwiftUI.Section(L("Temperature")) {
                    Stepper(value: $c.maxTemperature, in: -30...45) { LabeledContent(L("Highest"), value: Texts.degrees(c.maxTemperature)) }
                    Stepper(value: $c.minTemperature, in: -40...35) { LabeledContent(L("Lowest"), value: Texts.degrees(c.minTemperature)) }
                }
                row(.pressure, $c.pressure, 970...1050, 1)
            }
            .onChange(of: force) { _, f in c.windKnots = Self.knots[Int(f)] }
            .navigationTitle(Text(L("Today’s conditions"))).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L("Cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("Save")) {
                        c.day = HalcyonWindow.calendar(model.state.place.timeZone).startOfDay(for: Model.now)
                        c.minTemperature = min(c.minTemperature, c.maxTemperature)
                        model.change { $0.observation = c }; dismiss()
                    }
                    .accessibilityIdentifier("save-conditions")
                }
            }
        }
    }
    private func row(_ f: HalcyonScore.Factor, _ value: Binding<Double>, _ range: ClosedRange<Double>, _ step: Double) -> some View {
        SwiftUI.Section {
            LabeledContent { Text(Texts.value(f, c)).monospacedDigit() } label: { Label(Texts.factor(f), systemImage: Texts.symbol(f)) }
            Slider(value: value, in: range, step: step) { Text(Texts.factor(f)) }.accessibilityValue(Texts.value(f, c)).accessibilityIdentifier("slider-\(f.rawValue)")
        }
    }
}
