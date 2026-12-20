// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import Foundation
import Observation
@preconcurrency import UserNotifications

/// Keeps the system's pending notifications equal to the plan. All of them are local; there is no push server.
@MainActor @Observable
final class Notifier: NSObject, UNUserNotificationCenterDelegate {
    private(set) var isDenied = false
    @ObservationIgnored private var work: Task<Void, Never>?
    private var center: UNUserNotificationCenter { .current() }

    func start() { center.delegate = self; Task { await refresh() } }
    func refresh() async { isDenied = await center.notificationSettings().authorizationStatus == .denied }

    /// Asked only when the person saves an alarm. The system shows its question once.
    func ask() async {
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
        await refresh()
    }

    func apply(_ plan: [PlannedAlarm]) {
        let before = work, requests = plan.map(Self.request)
        work = Task {
            await before?.value                              // one at a time, in order
            let wanted = Set(requests.map(\.identifier))
            let pending = await center.pendingNotificationRequests().map(\.identifier)
            center.removePendingNotificationRequests(withIdentifiers: pending.filter { !wanted.contains($0) })
            for r in requests { try? await center.add(r) }
        }
    }

    static func request(_ p: PlannedAlarm) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = p.alarm.leadDays > 0 ? "\(Texts.moment(p.alarm.moment)) · \(L("Days to go: \(p.alarm.leadDays)"))" : Texts.moment(p.alarm.moment)
        content.body = Texts.alarmBody(p)
        content.threadIdentifier = "alcyone"
        content.interruptionLevel = p.alarm.sound == .silent ? .passive : .timeSensitive
        #if os(watchOS)
        content.sound = p.alarm.sound == .silent ? nil : .default       // the watch has no custom sounds
        #else
        content.sound = switch p.alarm.sound {
        case .silent: nil
        case .system: .default
        case .kingfisher: UNNotificationSound(named: UNNotificationSoundName("kingfisher.wav"))
        case .waves: UNNotificationSound(named: UNNotificationSoundName("waves.wav"))
        }
        #endif
        // In UTC, so that the alarm rings at the same moment when you travel to another time zone.
        var parts = HalcyonWindow.calendar(.gmt).dateComponents([.year, .month, .day, .hour, .minute, .second], from: p.date)
        parts.timeZone = .gmt
        return UNNotificationRequest(identifier: p.id, content: content, trigger: UNCalendarNotificationTrigger(dateMatching: parts, repeats: false))
    }

    // Completion handlers on purpose. The async forms answer the system from a background thread, and iOS then stops the app.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent n: UNNotification,
                                            withCompletionHandler done: @escaping @Sendable (UNNotificationPresentationOptions) -> Void) {
        Task { @MainActor in done([.banner, .list, .sound]) }
    }
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive r: UNNotificationResponse,
                                            withCompletionHandler done: @escaping @Sendable () -> Void) {
        Task { @MainActor in done() }
    }
}
