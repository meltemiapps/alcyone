// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

struct AlarmsView: View {
    @Environment(Model.self) private var model
    @State private var editing: HalcyonAlarm?

    var body: some View {
        let next = AlarmPlanner.plan(model.state, now: Model.now).first
        Page(title: L("Alarms")) {
            if model.notifier.isDenied {
                VStack(alignment: .leading, spacing: 10) {
                    Label(L("Notifications are off, so alarms cannot ring."), systemImage: "bell.slash.fill").font(.headline)
                    if let url = URL(string: UIApplication.openSettingsURLString) { Link(L("Open Settings"), destination: url) }
                }
                .glassCard()
            }
            if let next {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L("Next alarm")).font(.subheadline).foregroundStyle(Color.soft)
                    Text("\(Texts.longDay(next.date, next.place.timeZone)), \(Texts.time(next.date, next.place.timeZone))").font(.system(.title3, design: .serif).weight(.semibold))
                }
                .glassCard().accessibilityIdentifier("next-alarm")
            }
            if model.state.alarms.isEmpty {
                Text(L("Let the kingfisher tell you when the Alcyone days begin.")).font(.headline).glassCard()
            }
            ForEach(model.state.alarms) { a in
                HStack {
                    Button { editing = a } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(Texts.clock(a.minutes)).font(.system(.title, design: .rounded).weight(.semibold).monospacedDigit())
                            Text(Texts.moment(a.moment)).font(.headline)
                            Text([a.leadDays > 0 ? L("Days before: \(a.leadDays)") : nil, a.placeID.flatMap(PlaceCatalog.place).map(Texts.place), Texts.sound(a.sound)].compactMap { $0 }.joined(separator: " · "))
                                .font(.subheadline).foregroundStyle(Color.soft)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading).contentShape(.rect)
                    }
                    .buttonStyle(.plain).accessibilityIdentifier("alarm-\(a.moment.rawValue)")
                    Toggle(Texts.moment(a.moment), isOn: Binding(get: { a.isOn }, set: { on in var b = a; b.isOn = on; model.save(b) })).labelsHidden()
                }
                .glassCard()
            }
            Button { editing = HalcyonAlarm(moment: .firstDay) } label: { Label(L("Add an alarm"), systemImage: "plus") }
                .buttonStyle(GlassButtonStyle(prominent: true)).accessibilityIdentifier("add-alarm")
            quiet
            Text(L("Alarms arrive as notifications. Silent mode and Focus can mute them.")).font(.footnote).foregroundStyle(Color.soft).frame(maxWidth: .infinity, alignment: .leading)
        }
        .sheet(item: $editing) { AlarmEditor(alarm: $0, isNew: !model.state.alarms.contains($0)) }
    }

    private var quiet: some View {
        let q = model.state.quiet
        return VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: Binding(get: { q.isOn }, set: { on in model.change { $0.quiet.isOn = on } })) { Text(L("Quiet hours")).font(.headline) }.accessibilityIdentifier("quiet-toggle")
            if q.isOn {
                DatePicker(L("From"), selection: minutes(q.start) { m in model.change { $0.quiet.start = m } }, displayedComponents: .hourAndMinute)
                DatePicker(L("Until"), selection: minutes(q.end) { m in model.change { $0.quiet.end = m } }, displayedComponents: .hourAndMinute)
            }
            Text(L("An alarm inside quiet hours waits until they end.")).font(.footnote).foregroundStyle(Color.soft)
        }
        .glassCard()
    }
}

/// Minutes after midnight as a date for a time picker.
@MainActor func minutes(_ value: Int, set: @escaping (Int) -> Void) -> Binding<Date> {
    let c = Calendar.current
    return Binding(get: { c.date(bySettingHour: value / 60, minute: value % 60, second: 0, of: .now) ?? .now },
                   set: { let p = c.dateComponents([.hour, .minute], from: $0); set((p.hour ?? 0) * 60 + (p.minute ?? 0)) })
}

struct AlarmEditor: View {
    @Environment(Model.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State var alarm: HalcyonAlarm
    let isNew: Bool

    var body: some View {
        NavigationStack {
            Form {
                SwiftUI.Section {
                    Picker(L("When"), selection: $alarm.moment) { ForEach(HalcyonAlarm.Moment.allCases, id: \.self) { Text(Texts.moment($0)).tag($0) } }.accessibilityIdentifier("moment")
                    DatePicker(L("Time"), selection: minutes(alarm.minutes) { alarm.minutes = $0 }, displayedComponents: .hourAndMinute)
                    Stepper(value: $alarm.leadDays, in: 0...30) { Text(L("Days before: \(alarm.leadDays)")) }
                } footer: {
                    if alarm.moment == .fairDay { Text(L("Needs the forecast. The plan is renewed each time you open the app.")) }
                }
                SwiftUI.Section {
                    Picker(L("Place"), selection: $alarm.placeID) {
                        Text(L("Same as the app")).tag(String?.none)
                        ForEach(PlaceCatalog.all) { p in Text(verbatim: "\(Texts.place(p)), \(Lang.shared.country(p.country))").tag(Optional(p.id)) }
                    }
                    .pickerStyle(.navigationLink)
                    Picker(L("Sound"), selection: $alarm.sound) { ForEach(AlarmSound.allCases, id: \.self) { Text(Texts.sound($0)).tag($0) } }
                }
                if !isNew { Button(L("Delete alarm"), role: .destructive) { model.delete(alarm); dismiss() }.accessibilityIdentifier("delete-alarm") }
            }
            .navigationTitle(Text(L("Alarm"))).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L("Cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(L("Save")) { model.save(alarm); dismiss() }.accessibilityIdentifier("save-alarm") }
            }
        }
    }
}
