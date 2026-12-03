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

    @Environment(\.dismiss) private var dismiss

    // MARK: - Valores da tela (só visual, por enquanto)
    // Depois, trocar por propriedades do formViewModel.

    @State private var name = ""
    @State private var hasExams = false
    @State private var exams = [ExamDraft()]
    @State private var difficulty: Int? = nil
    @State private var color = "LightOrange"

    // MARK: - Tela

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    FormTextField(
                        label: "Nome do tema",
                        placeholder: "Insira o nome do seu tema",
                        text: $formViewModel.title
                    )

                    FormExamsCard(hasExams: $hasExams, exams: $exams)

                    // Dificuldade
                    VStack(alignment: .leading, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Dificuldade")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(Color("LabelColor"))
                            Text("Informe a dificuldade que acredita ter nesse tema")
                                .font(.caption)
                                .foregroundStyle(Color("InputSubtitle"))
                        }

                        DifficultyPicker(selection: Binding(
                            get: { formViewModel.helpLevel },
                            set: { formViewModel.helpLevel = $0 ?? 1 }
                        ))
                    }

                    // Cor
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Cor do tema")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(Color("LabelColor"))

                        ThemeColorPicker(selection: $formViewModel.colorKey)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
            .background(Color("BackgroundColorSheet"))
            .navigationTitle(formViewModel.isEditing ? "Editar tema" : "Inserir tema")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Fechar (X em vidro)
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) {
                        dismiss()
                    }
                    .tint(.primary)
                }

                // Salvar (check em vidro preenchido)
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        do {
                            try formViewModel.save()
                            dismiss()
                        } catch {
                            print("Erro ao salvar: \(error)")
                        }
                    }
                    .tint(Color("ButtonColor"))
                    .disabled(!formViewModel.canSave)
                }
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(for: Theme.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let repository = ThemeRepository(context: container.mainContext)
    return ThemeFormView(formViewModel: ThemeFormViewModel(repository: repository))
}
