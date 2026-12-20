// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
#if os(iOS)
import ActivityKit
import Foundation

/// The countdown on the Lock Screen and in the Dynamic Island.
struct DaysActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Counts down to the first day, or through the days to the end.
        var from: Date
        var until: Date
        var isDuring: Bool
    }
    var place: String
}
#endif
