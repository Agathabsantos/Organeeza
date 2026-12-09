//
//  StudySession.swift
//  Organeeza
//
//  Created by Pedro Canute on 06/12/26.
//

import Foundation
import SwiftData

/// Registra a duração efetivamente estudada em uma sessão.
///
/// O repositório cria uma sessão a cada lançamento manual ou salvamento do cronômetro. Para registrar
/// dez minutos, use `try repository.addStudySession(to: theme, duration: 600)`. O Meu Ritmo soma essas
/// durações.
@Model
final class StudySession {
    var duration: TimeInterval
    var recordedAt: Date

    init(duration: TimeInterval, recordedAt: Date = .now) {
        self.duration = duration
        self.recordedAt = recordedAt
    }
}
