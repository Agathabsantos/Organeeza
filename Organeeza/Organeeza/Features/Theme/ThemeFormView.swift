//
//  ThemeFormView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI
import SwiftData

/// Formulário de criação ou edição de um tema.
///
/// O coordenador apresenta `ThemeFormView(formViewModel: model)` em uma sheet. Crie a view model com o
/// tema existente para editar ou apenas com o repositório para cadastrar.
struct ThemeFormView: View {
    @State var formViewModel: ThemeFormViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var confirmsThemeDeletion = false
    @State private var errorTitle = ""
    @State private var showsError = false
    @State private var errorMessage = ""

    // MARK: - Tela

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    ThemeFormFields(formViewModel: formViewModel)
                    if let title = formViewModel.savedTitle {
                        Button(role: .destructive) {
                            confirmsThemeDeletion = true
                        } label: {
                            Label("Excluir tema", systemImage: "trash")
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.bordered)
                        .tint(Color("ToggleActiveColor"))
                        .alert("Excluir “\(title)”?", isPresented: $confirmsThemeDeletion) {
                            Button("Cancelar", role: .cancel) {}
                            Button("Excluir tema", role: .destructive) {
                                do {
                                    try formViewModel.delete()
                                    dismiss()
                                } catch {
                                    errorTitle = "Não foi possível excluir o tema"
                                    errorMessage = "Tente excluir o tema novamente."
                                    showsError = true
                                }
                            }
                        } message: {
                            Text("As avaliações e o histórico de estudo deste tema também serão excluídos. Essa ação é permanente.")
                        }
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
                    Button("Salvar", systemImage: "checkmark") {
                        do {
                            try formViewModel.save()
                            dismiss()
                        } catch {
                            errorMessage = (error as? LocalizedError)?.errorDescription
                                ?? "Tente salvar o tema novamente."
                            errorTitle = "Não foi possível salvar o tema"
                            showsError = true
                        }
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glassProminent)
                    .tint(Color("ButtonColor"))
                }
            }
        }
        .alert(errorTitle, isPresented: $showsError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
}

/// Campos usados no cadastro e na edição do tema selecionado.
///
/// Dentro de `ThemeFormView`, use `ThemeFormFields(formViewModel: formViewModel)`. Os campos escrevem no
/// mesmo rascunho que a tela valida ao salvar.
struct ThemeFormFields: View {
    @Bindable var formViewModel: ThemeFormViewModel
    @Environment(\.formStyle) private var formStyle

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
        }
    }
}

#Preview {
    let container = try! ModelContainer(for: Theme.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let repository = ThemeRepository(context: container.mainContext)
    return ThemeFormView(formViewModel: ThemeFormViewModel(repository: repository))
}
