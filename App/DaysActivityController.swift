// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import ActivityKit
import AlcyoneCore
import Foundation
import Observation

/// Starts and ends the Live Activity. iOS itself ends one after about eight hours.
@MainActor @Observable
final class DaysActivityController {
    private(set) var isRunning = !Activity<DaysActivityAttributes>.activities.isEmpty
    var isAvailable: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    func toggle(window: HalcyonWindow, status: HalcyonStatus, place: String) {
        if isRunning {
            isRunning = false
            Task { for a in Activity<DaysActivityAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) } }
            return
        }
        var isDuring = false
        if case .during = status { isDuring = true }
        let state = DaysActivityAttributes.ContentState(from: isDuring ? window.start : min(.now, window.start - 60), until: isDuring ? window.end : window.start, isDuring: isDuring)
        isRunning = (try? Activity.request(attributes: DaysActivityAttributes(place: place), content: .init(state: state, staleDate: state.until))) != nil
    }
}
