//
//  TimerViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 06/12/26.
//

import Foundation
import Observation

/// Controla o tempo de uma sessão de estudo antes e depois da meta.
///
/// Use ``studyBalance(at:)`` para exibir o cronômetro e ``elapsedTime(at:)``
/// para obter a duração estudada na sessão atual. Ambos os valores são expressos em segundos.
@MainActor
@Observable
final class TimerViewModel {
    private let theme: Theme
    private let saveTimerState: (TimeInterval, Date?) throws -> Void

    /// Tempo já pausado e início do trecho atual são compartilhados pelas abas.
    var accumulatedTime: TimeInterval { theme.timerAccumulatedTime ?? 0 }
    var startedAt: Date? { theme.timerStartedAt }

    /// Sugestão atual do plano para o tema inteiro, em segundos.
    var plannedDuration: TimeInterval

    init(
        theme: Theme,
        plannedDuration: TimeInterval,
        saveTimerState: @escaping (TimeInterval, Date?) throws -> Void
    ) {
        self.theme = theme
        self.plannedDuration = plannedDuration
        self.saveTimerState = saveTimerState
    }

    var isRunning: Bool {
        startedAt != nil
    }
    
    /// Inicia ou retoma a sessão no instante indicado, preservando o tempo acumulado.
    /// Chamadas durante um trecho em andamento preservam o início desse trecho.
    func start(at date: Date = .now) throws {
        guard !isRunning else { return }
        try saveTimerState(accumulatedTime, date)
    }
    
    /// Retorna os segundos de estudo até o instante indicado, excluindo as pausas.
    func elapsedTime(at date: Date = .now) -> TimeInterval {
        theme.elapsedTimerTime(at: date)
    }
    
    var timerGoalDuration: TimeInterval { theme.timerGoalDuration ?? plannedDuration }

    /// Saldo em segundos entre a meta do relógio e o tempo estudado no tema.
    ///
    /// Desconta o histórico salvo e o tempo da sessão atual. Um saldo positivo indica quanto falta.
    /// Zero marca o instante da virada, e um saldo negativo indica quanto já foi estudado além da meta.
    func studyBalance(at date: Date = .now) -> TimeInterval {
        timerGoalDuration - theme.recordedStudyTime - elapsedTime(at: date)
    }
    
    /// Retorna os segundos que faltam para atingir a meta.
    ///
    /// Ao atingir a meta, o valor permanece em zero. Se a sessão continuar em andamento,
    /// ``elapsedTime(at:)`` inclui o tempo estudado além da meta.
    func remainingTime(at date: Date = .now) -> TimeInterval {
        max(0, studyBalance(at: date))
    }
    
    /// Acumula o tempo estudado até o instante indicado e pausa a contagem.
    func pause(at date: Date = .now) throws {
        guard isRunning else { return }
        
        try saveTimerState(elapsedTime(at: date), nil)
    }
    
    /// Descarta a sessão atual e para o cronômetro. As sessões já salvas permanecem no histórico.
    func reset() throws {
        try saveTimerState(0, nil)
    }
}
