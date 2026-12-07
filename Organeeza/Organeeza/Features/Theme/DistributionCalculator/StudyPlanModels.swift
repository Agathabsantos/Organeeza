//
//  StudyPlanModels.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 05/12/26.
//


import Foundation

/// Representa os dados de um tema necessários para gerar uma recomendação de planejamento.
///
/// Contém somente as informações utilizadas pela calculadora, evitando que ela dependa diretamente das entidades do banco.
struct ThemePlanningInput: Identifiable, Equatable {
    let id: UUID
    let title: String
    let helpLevel: Int
    let isManuallyPrioritized: Bool
    let examDates: [Date]

}


/// Representa a recomendação individual gerada para cada tema.
///
/// Reúne sua posição na classificação, pontuação de prioridade, composição dos pesos e quantidade de minutos recomendada.
struct ThemeRecommendation: Identifiable, Equatable {

    let id: UUID
    let title: String

    // Informações de prioridade.
    let priorityRank: Int
    let priorityScore: Double

    // Composição da pontuação.
    let difficultyWeight: Double
    let urgencyBonus: Double
    let manualPriorityBonus: Double

    // Informações da próxima avaliação.
    let nextExamDate: Date?

    // Tempo recomendado.
    let recommendedMinutes: Int

}


/// Representa o resultado completo de um planejamento.

struct StudyPlanFeedback: Equatable {

    let totalAvailableMinutes: Int
    let themes: [ThemeRecommendation]

}
