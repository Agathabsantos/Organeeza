//
//  StudySession.swift
//  Organeeza
//
//  Created by Pedro Canute on 06/12/26.
//

import Foundation
import SwiftData

/// Registra a duração efetivamente estudada em uma sessão.
@Model
final class StudySession {
    var duration: TimeInterval
    var recordedAt: Date

    init(duration: TimeInterval, recordedAt: Date = .now) {
        self.duration = duration
        self.recordedAt = recordedAt
    }
}
