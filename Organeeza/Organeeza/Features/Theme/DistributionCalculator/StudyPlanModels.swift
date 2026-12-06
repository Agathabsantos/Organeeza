//
//  StudyPlanModels.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 05/12/26.
//


import Foundation

// MARK: - Dados de entrada de cada tema

/// Informações de um tema necessárias para realizar a recomendação.
struct ThemePlanningInput: Identifiable, Equatable {

    let id: UUID
    let title: String
    let helpLevel: Int
    let isManuallyPrioritized: Bool
    let examDates: [Date]

}


// MARK: - Recomendação individual de cada tema

/// Resultado do cálculo realizado para um tema.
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


// MARK: - Resultado completo da recomendação

/// Reúne todas as recomendações produzidas pela calculadora.
struct StudyPlanFeedback: Equatable {

    let totalAvailableMinutes: Int
    let themes: [ThemeRecommendation]

}
