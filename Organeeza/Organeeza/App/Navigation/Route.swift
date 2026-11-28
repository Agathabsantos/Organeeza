//
//  Route.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import Foundation

/// Telas que entram  na pilha de navegação (push)
enum Route: Hashable {
    /// Detalhe de um objetivo, com abas e Cronometro
    case objectiveDetail(Objective)
}

/// Telas apresentadas como sheet
enum Sheet: Identifiable {
    /// Tempo disponível
    case availableTime
    
    /// Formulário de criação de objetivo
    case newObjective
    
    /// Edição de um objetivo existente
    case editObjective(Objective)
    
    /// Registro manual de tempo de estudo
    case manualTime(Objective)
    
    /// Edição do nome e das horas semanais do usuário.
    case editProfile
    
    var id: String {
        switch self {
        case .availableTime: "availableTime"
        case .newObjective: "newObjective"
        case .editObjective: "editObjective"
        case .manualTime: "manualTime"
        case .editProfile: "editProfile"
        }
    }
}
