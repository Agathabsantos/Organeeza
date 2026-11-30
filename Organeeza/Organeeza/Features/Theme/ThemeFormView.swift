//
//  ThemeFormView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI

/// Formulário de tema, usado para criar ou editar
///
/// - Se `theme` for `nil`, cria um tema novo
/// - Se receber um tema, edita esse tema

struct ThemeFormView: View {
    var theme: Theme?

    /// Indica se a tela está no modo de edição.
    private var isEditing: Bool { theme != nil }

    var body: some View {
        Text(isEditing ? "Editar Tema" : "Novo Tema")
    }
}

#Preview("Novo") {
    ThemeFormView()
}
