//
//  ObjectiveFormView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI

/// Formulário de objetivo, usado para criar ou editar
///
/// - Se `objective` for `nil`, cria um objetivo novo
/// - Se receber um objetivo, edita esse objetivo

struct ObjectiveFormView: View {
    var objective: Objective?

    /// Indica se a tela está no modo de edição.
    private var isEditing: Bool { objective != nil }

    var body: some View {
        Text(isEditing ? "Editar objetivo" : "Novo objetivo")
    }
}

#Preview("Novo") {
    ObjectiveFormView()
}
