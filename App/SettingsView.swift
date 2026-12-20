// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

struct SettingsView: View {
    @Environment(Model.self) private var model

    var body: some View {
        @Bindable var lang = Lang.shared
        Page(title: L("Settings")) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(L("Language")).font(.headline); Spacer()
                    Picker(L("Language"), selection: $lang.choice) {
                        Text(L("Same as device")).tag(String?.none)
                        ForEach(Languages.supported, id: \.self) { Text(verbatim: Lang.ownName($0)).tag(Optional($0)) }
                    }
                    .accessibilityIdentifier("language")
                }
                HStack {
                    Text(L("If the device’s language is missing")).font(.subheadline); Spacer()
                    Picker(L("If the device’s language is missing"), selection: $lang.fallback) { Text(verbatim: "English").tag("en"); Text(verbatim: "Ελληνικά").tag("el") }.accessibilityIdentifier("fallback")
                }
                HStack {
                    Text(L("Haptics")).font(.subheadline); Spacer()
                    Toggle(L("Haptics"), isOn: Binding(get: { model.state.haptics }, set: { on in model.change { $0.haptics = on } }))
                }
            }
            .labelsHidden().glassCard()
            .onChange(of: lang.code) { model.languageChanged() }
            NavigationLink { PrivacyView() } label: { Label(L("Privacy"), systemImage: "hand.raised.fill") }.buttonStyle(GlassButtonStyle()).accessibilityIdentifier("privacy")
            NavigationLink { LicenseView() } label: { Label(L("Licence: GPLv3"), systemImage: "doc.text.fill") }.buttonStyle(GlassButtonStyle()).accessibilityIdentifier("license")
            VStack(spacing: 8) {
                LogoView(size: 110)
                Text(verbatim: "Αλκυόνη • Alcyone").font(.system(.title2, design: .serif).weight(.semibold))
                Text(verbatim: "\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "") (\(Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""))").font(.footnote).foregroundStyle(Color.soft)
                Link("meltemiapps.co.uk", destination: URL(string: "https://www.meltemiapps.co.uk")!)
            }
            .frame(maxWidth: .infinity).glassCard()
        }
    }
}

struct PrivacyView: View {
    @State private var report: PrivacyAudit.Report?
    var body: some View {
        Page(title: L("Privacy")) {
            VStack(alignment: .leading, spacing: 12) {
                Text(L("Alcyone collects nothing.")).font(.system(.title2, design: .serif).weight(.semibold)).accessibilityIdentifier("collects-nothing")
                Text(L("No accounts, no adverts, no analytics and no tracking. Your place, alarms and notes stay on your devices."))
                Text(L("The app uses the internet only if you turn on the forecast. Then it asks MET Norway directly."))
            }
            .glassCard()
            VStack(alignment: .leading, spacing: 10) {
                Text(L("Check this app now")).font(.headline)
                if let r = report {
                    check(L("No known tracking code found"), r.findings.isEmpty)
                    check(L("Privacy manifest declares no tracking and no collected data"), r.hasManifest && r.declaresNoTracking)
                    check(L("GPLv3 licence included"), r.hasLicense)
                } else { ProgressView().tint(.white) }
            }
            .glassCard().accessibilityIdentifier(report?.passes == true ? "audit-passed" : "audit")
        }
        .task { report = await Task.detached { PrivacyAudit.audit(bundle: Bundle.main.bundleURL) }.value }
    }
    private func check(_ text: String, _ ok: Bool) -> some View {
        Label(text, systemImage: ok ? "checkmark.circle.fill" : "xmark.octagon.fill").foregroundStyle(ok ? Color.foam : Color.amber)
    }
}

struct LicenseView: View {
    @State private var text = ""
    var body: some View {
        Page(title: L("Licence: GPLv3")) {
            Text(L("Alcyone is free software. You may use, study, share and change it under the GNU General Public License, version 3 or later.")).glassCard()
            Text(verbatim: text).font(.system(.caption, design: .monospaced)).glassCard()
        }
        .task { text = Bundle.main.url(forResource: "LICENSE", withExtension: nil).flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "" }
    }
}
