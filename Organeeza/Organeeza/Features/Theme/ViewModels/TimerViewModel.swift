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
    /// Soma dos trechos de estudo já pausados, em segundos. O trecho em andamento é calculado à parte.
    private(set) var accumulatedTime: TimeInterval = 0
    private(set) var startedAt: Date?
    
    /// Meta de tempo atribuída a esta sessão, em segundos.
    private(set) var plannedDuration: TimeInterval

    init(plannedDuration: TimeInterval, accumulatedTime: TimeInterval = 0, startedAt: Date? = nil
    ) {
        self.plannedDuration = plannedDuration
        self.accumulatedTime = accumulatedTime
        self.startedAt = startedAt
    }
    
    func restore(accumulatedTime: TimeInterval, startedAt: Date?, plannedDuration: TimeInterval
    ) {
        self.accumulatedTime = accumulatedTime
        self.startedAt = startedAt
        self.plannedDuration = plannedDuration
    }
    
    
    var isRunning: Bool {
        startedAt != nil
    }
    
    /// Inicia ou retoma a sessão no instante indicado, preservando o tempo acumulado.
    /// Chamadas durante um trecho em andamento preservam o início desse trecho.
    func start(at date: Date = .now) {
        guard startedAt == nil else { return }
        startedAt = date
    }
    
    /// Retorna os segundos de estudo até o instante indicado, excluindo as pausas.
    func elapsedTime(at date: Date = .now) -> TimeInterval {
        guard let startedAt else { return accumulatedTime }
        
        let currentInterval = date.timeIntervalSince(startedAt)
        return accumulatedTime + currentInterval
    }
    
    /// Retorna os segundos que faltam para atingir a meta.
    ///
    /// Ao atingir a meta, o valor permanece em zero. Se a sessão continuar em andamento,
    /// ``elapsedTime(at:)`` inclui o tempo estudado além da meta.
    func remainingTime(at date: Date = .now) -> TimeInterval {
        max(0, plannedDuration - elapsedTime(at: date))
    }
    
    /// Acumula o tempo estudado até o instante indicado e pausa a contagem.
    func pause(at date: Date = .now) {
        guard isRunning else { return }
        
        accumulatedTime = elapsedTime(at: date)
        startedAt = nil
    }
    
    /// Zera o tempo estudado e deixa o cronômetro parado, pronto para recomeçar com a mesma meta.
    func reset() {
        startedAt = nil
        accumulatedTime = 0
    }
    
    ///Recupera o tempo total estudado e desconta da duração planejada, para que sempre que o usuário encerre o cronômetro, ele apareça com o tempo total descontando o que o usuário já gastou. 
    func completeSession() {
        let studiedTime = elapsedTime()

        plannedDuration = max(0, plannedDuration - studiedTime)

        reset()
    }
}
