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

    @State private var showsSaveError = false

    // MARK: - Tela

    var body: some View {
        NavigationStack {
            ScrollView {
                ThemeFormFields(formViewModel: formViewModel, onDeleted: { dismiss() })
                    .padding(.horizontal, 24)
                    .padding(.vertical, 16)
            }
            .background(Color("BackgroundColorSheet"))
            .navigationTitle(formViewModel.isEditing ? "Editar tema" : "Inserir tema")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Não foi possível salvar o tema.", isPresented: $showsSaveError) {
                Button("OK", role: .cancel) {}
            }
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
                            showsSaveError = true
                        }
                    }
                    .tint(Color("ButtonColor"))
                    .disabled(!formViewModel.canSave)
                }
            }
        }
    }
}

/// Campos usados no cadastro e na edição do tema selecionado.
struct ThemeFormFields: View {
    @Bindable var formViewModel: ThemeFormViewModel
    @Environment(\.formStyle) private var formStyle
    let onDeleted: () -> Void
    @State private var confirmsDeletion = false
    @State private var showsDeleteError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .trailing, spacing: 4) {
                FormTextField(
                    label: "Nome do tema",
                    placeholder: "Insira o nome do seu tema",
                    text: $formViewModel.title
                )
                Text("\(formViewModel.titleCharacterCount)/\(Theme.maxTitleLength) caracteres")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(formViewModel.titleCharacterCount > Theme.maxTitleLength ? Color.red : .secondary)
            }

            FormExamsCard(formViewModel: formViewModel)

            VStack(alignment: .leading, spacing: 4) {
                Toggle("Priorizar este tema", isOn: $formViewModel.isPriority)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color("LabelColor"))
                    .tint(Color("ToggleActiveColor"))
                    .padding(.horizontal, 16)
                    .frame(minHeight: 40)
                    .background(formStyle.fieldColor, in: .rect(cornerRadius: 20))
                    .overlay {
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(formStyle.borderColor)
                            .allowsHitTesting(false)
                    }
                Text("O tema pode aparecer mais acima na lista de prioridades.")
                    .font(.caption)
                    .foregroundStyle(Color("InputSubtitle"))
            }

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

            if let savedTitle = formViewModel.savedTitle {
                Button(role: .destructive) {
                    confirmsDeletion = true
                } label: {
                    Label("Excluir tema", systemImage: "trash")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .tint(Color("ToggleActiveColor"))
                .alert("Excluir “\(savedTitle)”?", isPresented: $confirmsDeletion) {
                    Button("Cancelar", role: .cancel) {}
                    Button("Excluir tema", role: .destructive) {
                        do {
                            try formViewModel.delete()
                            onDeleted()
                        } catch {
                            showsDeleteError = true
                        }
                    }
                } message: {
                    Text("As avaliações vinculadas também serão excluídas. Essa ação é permanente.")
                }
                if showsDeleteError {
                    Text("Não foi possível excluir o tema. Tente novamente.")
                        .font(.footnote)
                        .foregroundStyle(.red)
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
