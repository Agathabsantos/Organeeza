//
//  ThemeViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 03/12/26.
//

import Foundation
import SwiftData

/// Executa a exclusão de temas solicitada pela grade de pastas.
///
/// A aba injeta `ThemeViewModel(repository: repository)` em `ThemeView`. Após confirmar, a tela chama
/// `try themeViewModel.delete(theme: theme)`.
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
