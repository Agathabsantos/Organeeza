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
///
/// O `GenerateStudyPlanUseCase` monta uma entrada por tema antes de chamar `generateStudyPlan`. Preserve
/// o identificador do tema para associar a recomendação ao card correto.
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
///
/// No Meu Ritmo, encontre o item de mesmo identificador em `studyPlan.themes`. Use `priorityRank` para
/// ordenar e `recommendedMinutes` como meta do tema.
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


/// Resultado da distribuição do tempo disponível entre os temas.
///
/// Após chamar `GenerateStudyPlanUseCase.execute`, consulte `totalAvailableMinutes` para o orçamento do
/// plano e `themes` para os minutos e a posição de cada tema.
struct StudyPlanFeedback: Equatable {

    let totalAvailableMinutes: Int
    let themes: [ThemeRecommendation]

}
