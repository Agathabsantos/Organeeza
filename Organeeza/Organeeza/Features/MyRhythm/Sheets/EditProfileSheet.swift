//
//  EditProfileSheet.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI

/// Sheet "Editar meu Ritmo": nome do usuário e disponibilidade de estudo.
struct EditProfileSheet: View {
    @Environment(\.dismiss) private var dismiss

    // MARK: - Valores da tela (só visual, por enquanto)
    // Depois, preencher com os dados do User e salvar pelo repository.

    @State private var name = ""
    @State private var schedule = "Semanalmente"
    @State private var days = ""
    @State private var hours = 0
    @State private var minutes = 0
    @State private var isShowingTimeSheet = false

    /// Indica se o usuário ainda não escolheu um tempo.
    private var isTimeEmpty: Bool {
        hours == 0 && minutes == 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Foto
                    ProfileAvatar(size: 112, showsCameraBadge: true)
                        .frame(maxWidth: .infinity)

                    // Nome
                    FormTextField(
                        label: "Seu nome",
                        placeholder: "Usuário",
                        text: $name
                    )

                    // Meu ritmo
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Meu ritmo")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Color("LabelColor"))
                            .padding(.bottom, -6)

                        FormPicker(
                            label: "Como quer definir sua agenda de estudos?",
                            options: ["Diariamente", "Semanalmente", "Quinzenalmente", "Mensalmente"],
                            selection: $schedule
                        )

                        if schedule == "Diariamente" {
                            FormTextField(
                                label: "Quer definir quantos dias?",
                                placeholder: "Ex: 30",
                                text: $days
                            )
                            .keyboardType(.numberPad)
                        }

                        FormSelectField(
                            label: "Qual seu tempo disponível nesse intervalo?",
                            placeholder: "Selecione o tempo",
                            value: isTimeEmpty ? nil : "\(hours)h \(minutes)min"
                        ) {
                            isShowingTimeSheet = true
                        }
                    }
                    .animation(.default, value: schedule)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .environment(\.formStyle, .sheet)
            }
            .background(Color("BackgroundColorSheet"))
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
                        // Próximo passo: salvar no User
                        dismiss()
                    }
                    .tint(Color("ButtonColor"))
                }
            }
            .sheet(isPresented: $isShowingTimeSheet) {
                TimePickerSheet(title: "Tempo disponível", hours: $hours, minutes: $minutes)
            }
        }
    }
}

#Preview {
    Text("Tela de fundo")
        .sheet(isPresented: .constant(true)) {
            EditProfileSheet()
        }
}
