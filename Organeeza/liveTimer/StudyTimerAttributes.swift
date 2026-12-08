//
//  StudyTimerAttributes.swift
//  Organeeza
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import Foundation

nonisolated struct StudyTimerAttributes: ActivityAttributes {
    let themeID: UUID

    struct ContentState: Codable, Hashable {
        var themeTitle: String
        var colorKey: String? = nil
        var phase: Phase
    }

    enum Phase: Codable, Hashable {
        case running(startedAt: Date, endsAt: Date)
        case paused(remainingSeconds: TimeInterval)
    }
}
