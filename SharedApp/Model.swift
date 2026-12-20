// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import Foundation
import Observation
import WidgetKit

/// The app's data and every change to it. The iPhone, iPad and Apple Watch apps all use this one.
@MainActor @Observable
final class Model {
    static let isUITest = ProcessInfo.processInfo.arguments.contains("-uitest")
    enum ForecastStatus { case idle, loading, failed }

    private(set) var state: AppState
    private(set) var saveFailed = false
    private(set) var forecastStatus = ForecastStatus.idle
    @ObservationIgnored private let store: Store
    @ObservationIgnored private let client: ForecastClient
    @ObservationIgnored let notifier = Notifier()
    @ObservationIgnored private var sync: Sync?
    @ObservationIgnored private let ownsAlarms: Bool

    init(ownsAlarms: Bool, client: ForecastClient = ForecastClient()) {
        self.ownsAlarms = ownsAlarms; self.client = client
        var store = AppGroup.store
        if Self.isUITest {
            // UI tests start from a clean folder of their own and never touch real data.
            store = Store(folder: URL.temporaryDirectory.appending(path: "uitest"))
            try? FileManager.default.removeItem(at: store.folder)
            Lang.shared.choice = nil; Lang.shared.fallback = "en"
        }
        self.store = store
        state = store.load()
        if Self.isUITest { state.move(to: PlaceCatalog.athens) }
        if ProcessInfo.processInfo.arguments.contains("-demo") { state = .demo(now: Model.now) }
    }

    /// The current time, or the one a test or a screenshot asks for with -now 2026-12-24T10:00:00Z.
    nonisolated static var now: Date {
        guard let s = UserDefaults.standard.string(forKey: "now"), let d = ISO8601DateFormatter().date(from: s) else { return .now }
        return d
    }

    func start() {
        notifier.start()
        if Self.isUITest, case let s = UserDefaults.standard.double(forKey: "ring"), s > 0 {
            // A UI test asks for one real alarm, -ring 20 seconds from now.
            Task { await notifier.ask(); notifier.apply([PlannedAlarm(id: "uitest", alarm: HalcyonAlarm(moment: .solstice), place: state.place, date: .now + s, day: .now)]) }
        }
        guard !Self.isUITest else { return }
        sync = Sync(received: { [weak self] in self?.receive($0) }, ready: { [weak self] in self?.send() })
        replan()
    }

    func change(_ edit: (inout AppState) -> Void) {
        var new = state
        edit(&new)
        guard new != state else { return }
        state = new
        do { try store.save(new); saveFailed = false } catch { saveFailed = true }
        replan(); send()
        WidgetCenter.shared.reloadAllTimelines()
    }
    func retrySave() { do { try store.save(state); saveFailed = false } catch { saveFailed = true } }
    func languageChanged() { replan(); send(); WidgetCenter.shared.reloadAllTimelines() }

    func replan() {
        guard ownsAlarms, !Self.isUITest else { return }
        notifier.apply(AlarmPlanner.plan(state, now: .now))
    }

    // MARK: Alarms
    func save(_ alarm: HalcyonAlarm) {
        change { s in if let i = s.alarms.firstIndex(where: { $0.id == alarm.id }) { s.alarms[i] = alarm } else { s.alarms.append(alarm) } }
        if !Self.isUITest { Task { await notifier.ask(); replan() } }
    }
    func delete(_ alarm: HalcyonAlarm) { change { $0.alarms.removeAll { $0.id == alarm.id } } }

    // MARK: Forecast
    /// Does nothing unless the person turned the forecast on. Asks at most once every two hours for the same place.
    func refreshForecast(force: Bool = false) async {
        guard state.usesForecast, forecastStatus != .loading, !Self.isUITest else { return }
        if !force, let d = state.forecastDate, abs(d.timeIntervalSinceNow) < 7200 { return }
        forecastStatus = .loading
        let place = state.place
        do {
            let days = try await client.days(for: place)
            // The person may have chosen another place or turned the forecast off in the meantime.
            if state.place == place && state.usesForecast { change { $0.forecast = days; $0.forecastDate = .now } }
            forecastStatus = .idle
        } catch { forecastStatus = .failed }
    }

    // MARK: Apple Watch
    private func send() { sync?.send(.init(state: state, language: Lang.shared.choice)) }
    private func receive(_ p: Sync.Payload) {
        guard !ownsAlarms else { return }                   // the iPhone decides, the watch follows
        Lang.shared.choice = p.language
        state = p.state
        do { try store.save(p.state); saveFailed = false } catch { saveFailed = true }
        WidgetCenter.shared.reloadAllTimelines()
    }
}

extension AppState {
    /// Sample content for tests and screenshots. The weather in it is invented.
    static func demo(now: Date) -> AppState {
        var s = AppState(place: PlaceCatalog.athens)
        let w = HalcyonWindow.current(at: now, place: s.place), c = w.calendar, today = c.startOfDay(for: now)
        s.alarms = [HalcyonAlarm(moment: .firstDay, minutes: 9 * 60, leadDays: 1), HalcyonAlarm(moment: .solstice, minutes: 7 * 60 + 30, sound: .waves),
                    HalcyonAlarm(moment: .fairDay, minutes: 8 * 60, isOn: false)]
        let sample: [(Double, Double, Double, Double, Double)] = [(16, 8, 4, 1.2, 1027), (15, 7, 5, 2.6, 1025), (14, 6, 9, 3.4, 1021), (12, 5, 17, 6, 1009), (11, 3, 12, 5, 1012), (14, 6, 5, 2, 1023)]
        s.forecast = sample.enumerated().map { i, v in
            DayConditions(day: c.date(byAdding: .day, value: i, to: today) ?? today, maxTemperature: v.0, minTemperature: v.1, windKnots: v.2, cloudOktas: v.3, pressure: v.4)
        }
        s.usesForecast = true; s.forecastDate = now
        return s
    }
}
