//
//  EditProfileSheet.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI
import SwiftData

/// Formulário modal do Meu Ritmo para editar nome, avatar e disponibilidade de estudo.
///
/// Apresente `EditProfileSheet(viewModel: EditProfileViewModel(repository: repository))` ao tocar no
/// lápis do resumo. O formulário salva ao confirmar.
struct EditProfileSheet: View {
    @State var viewModel: EditProfileViewModel
    @FocusState private var isDaysFocused: Bool
    
    @Environment(\.dismiss) private var dismiss

    // MARK: - Valores da tela (só visual, por enquanto)
    // Depois, preencher com os dados do User e salvar pelo repository.

    @State private var name = ""
    @State private var schedule = "Semanalmente"
    @State private var days = ""
    @State private var hours = 0
    @State private var minutes = 0
    @State private var isShowingTimeSheet = false
    /// Controla o alerta de erro ao salvar o perfil.
    @State private var showsSaveError = false
    /// Mensagem exibida no alerta de erro.
    @State private var saveErrorMessage = ""

    /// Indica se o usuário ainda não escolheu um tempo.
    private var isTimeEmpty: Bool {
        hours == 0 && minutes == 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    AvatarPicker(selectedAvatar: $viewModel.selectedAvatar)

                    // Nome
                    FormTextField(
                        label: "Seu nome",
                        placeholder: "Usuário",
                        text: $viewModel.name
                    )
                    .submitLabel(.next)
                    .onSubmit {
                        isDaysFocused = true
                    }

                    // Meu ritmo
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Meu ritmo")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color("LabelColor"))
                            .padding(.bottom, -6)

                        FormTextField(
                            label: "Quer definir seus estudos em quantos dias?",
                            placeholder: "Ex: 30",
                            text: $viewModel.days
                        )
                        .keyboardType(.numberPad)
                        .focused($isDaysFocused)
                        .onChange(of: viewModel.days) { _, newValue in
                            let onlyNumbers = String(newValue.filter(\.isNumber).prefix(3))
                            if onlyNumbers != newValue {
                                viewModel.days = onlyNumbers
                            }
                        }

                        FormTimePicker(
                            label: "Qual seu tempo disponível por dia?",
                            placeholder: "Selecione o tempo",
                            hours: $viewModel.hours,
                            minutes: $viewModel.minutes,
                            wheelHeight: 180
                        )
                    }
                    .animation(.default, value: schedule)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .environment(\.formStyle, .sheet)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always, axes: .vertical)
            .background(Color("BackgroundColorSheet"))
            .safeAreaBar(edge: .bottom, alignment: .trailing) {
                if isDaysFocused {
                    KeyboardDoneButton {
                        isDaysFocused = false
                    }
                }
            }
            .navigationTitle("Editar meu Ritmo")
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
                            try viewModel.save()
                            dismiss()
                        } catch {
                            saveErrorMessage = (error as? LocalizedError)?.errorDescription
                                ?? "Confira os dados e tente novamente."
                            showsSaveError = true
                        }
                    }
                    .tint(Color("ButtonColor"))
                    .disabled(!viewModel.canSave)
                }
            }
            .sheet(isPresented: $isShowingTimeSheet) {
                TimePickerSheet(title: "Tempo disponível", hours: $hours, minutes: $minutes)
            }
            .alert("Não foi possível salvar seu ritmo", isPresented: $showsSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(saveErrorMessage)
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: User.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let repository = UserRepository(context: container.mainContext)

    return Text("Tela de fundo")
        .sheet(isPresented: .constant(true)) {
            EditProfileSheet(viewModel: EditProfileViewModel(repository: repository))
        }
        .modelContainer(container)
}
