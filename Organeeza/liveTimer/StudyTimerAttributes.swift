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

        var startedAt: Date? {
            guard case let .running(startedAt, _) = self else { return nil }
            return startedAt
        }

        /// Na primeira virada de segundo após a meta, o cartão pode apresentar o sinal de excedente.
        var overtimeDate: Date? {
            guard case let .running(_, endsAt) = self else { return nil }
            return endsAt.addingTimeInterval(1)
        }
    }
}
