//
//  StudyTimerAttributes.swift
//  Organeeza
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import Foundation

/// Contrato compartilhado entre o app e a extensão para identificar a Live Activity de um tema.
///
/// Ao solicitar a atividade, use `StudyTimerAttributes(themeID: theme.id)`. Esse identificador permanece
/// fixo, enquanto título, cor e fase são enviados no estado atualizável.
nonisolated struct StudyTimerAttributes: ActivityAttributes {
    let themeID: UUID

    /// Parte atualizável da Live Activity do cronômetro.
    ///
    /// O app envia o nome do tema, sua chave de cor e a fase da sessão. A extensão lê `context.state` para
    /// montar o cartão da tela bloqueada e a Dynamic Island.
    struct ContentState: Codable, Hashable {
        var themeTitle: String
        var colorKey: String? = nil
        var phase: Phase
    }

    /// Representa o relógio em execução ou pausado na Live Activity.
    ///
    /// Em `.running`, `endsAt` marca o encontro com a meta. Em `.paused`, o saldo em segundos fica fixo e
    /// pode ser negativo quando há tempo excedente.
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
