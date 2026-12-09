//
//  TimerViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 06/12/26.
//

import Foundation
import Observation

/// Controla a contagem regressiva de uma sessão de estudo.
///
/// Use ``remainingTime(at:)`` para exibir o cronômetro e ``elapsedTime(at:)``
/// para obter a duração estudada na sessão atual. Ambos os valores são expressos em segundos.
@MainActor
@Observable
final class TimerViewModel {
    private let theme: Theme
    private let saveTimerState: (TimeInterval, Date?) throws -> Void

    /// Tempo já pausado e início do trecho atual são compartilhados pelas abas.
    var accumulatedTime: TimeInterval { theme.timerAccumulatedTime ?? 0 }
    var startedAt: Date? { theme.timerStartedAt }

    /// Meta de tempo atribuída a esta sessão, em segundos.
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
        guard let startedAt else { return accumulatedTime }
        
        let currentInterval = date.timeIntervalSince(startedAt)
        return accumulatedTime + currentInterval
    }
    
    func studyBalance(at date: Date = .now) -> TimeInterval {
        let savedTime = theme.studySessions.reduce(0) { $0 + $1.duration }
        return plannedDuration - savedTime - elapsedTime(at: date)
    }
    
    /// Retorna os segundos que faltam para atingir a meta.
    ///
    /// Ao atingir a meta, o valor permanece em zero. Se a sessão continuar em andamento,
    /// ``elapsedTime(at:)`` inclui o tempo estudado além da meta.
    func remainingTime(at date: Date = .now) -> TimeInterval {
        max(0, plannedDuration - elapsedTime(at: date))
    }
    
    /// Acumula o tempo estudado até o instante indicado e pausa a contagem.
    func pause(at date: Date = .now) throws {
        guard isRunning else { return }
        
        try saveTimerState(elapsedTime(at: date), nil)
    }
    
    /// Zera o tempo estudado e deixa o cronômetro parado, pronto para recomeçar com a mesma meta.
    func reset() throws {
        try saveTimerState(0, nil)
    }
}
