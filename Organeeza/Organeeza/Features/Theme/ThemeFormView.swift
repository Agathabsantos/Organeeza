//
//  ThemeFormView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI
import SwiftData

/// Formulário de criação ou edição de um tema.
struct ThemeFormView: View {
    @State var formViewModel: ThemeFormViewModel

    var body: some View {
        Text(formViewModel.isEditing ? "Editar Tema" : "Novo Tema")
    }
}

#Preview {
    let container = try! ModelContainer(for: Theme.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let repository = ThemeRepository(context: container.mainContext)
    return ThemeFormView(formViewModel: ThemeFormViewModel(repository: repository))
}
