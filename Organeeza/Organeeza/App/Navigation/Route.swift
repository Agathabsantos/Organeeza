//
//  Route.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import Foundation

/// Telas que entram  na pilha de navegação (push)
enum Route: Hashable {
    /// Detalhe de um tema, com abas e Cronometro
    case themeDetail(Theme)
}

/// Telas apresentadas como sheet
enum Sheet: Identifiable {
    /// Tempo disponível
    case availableTime
    
    /// Formulário de criação de tema
    case newTheme
    
    /// Edição de um tema existente
    case editTheme(Theme)
    
    /// Registro manual de tempo de estudo
    case manualTime(Theme)
    
    /// Edição do nome e das horas semanais do usuário.
    case editProfile
    
    var id: String {
        switch self {
        case .availableTime: "availableTime"
        case .newTheme: "newTheme"
        case .editTheme: "editTheme"
        case .manualTime: "manualTime"
        case .editProfile: "editProfile"
        }
    }
}
