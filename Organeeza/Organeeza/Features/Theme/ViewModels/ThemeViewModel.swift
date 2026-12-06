//
//  ThemeViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 03/12/26.
//

import Foundation
import SwiftData

/// Responsável pelo gerenciamento de exclusão de temas na tela.
@MainActor
@Observable
final class ThemeViewModel {
    private let repository: ThemeRepository
    
    init(repository: ThemeRepository) {
        self.repository = repository
    }
    
    /// Deleta um tema selecionado
    func delete(theme: Theme) throws {
        try repository.delete(theme: theme)
    }
}
