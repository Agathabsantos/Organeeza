//
//  WelcomeView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//

import SwiftUI

/// Tela de boas-vindas
struct WelcomeView: View {
    /// O que fazer quando o usuário toca em "Começar".
    var onFinish: () -> Void = {}

    // MARK: - Valores preenchidos pelo usuário

    @State private var name = ""
    @State private var schedule = "Selecione como quer definir"
    @State private var days = ""
    @State private var hours = 0
    @State private var minutes = 0

    /// Controla se a mini sheet de tempo está aberta.
    @State private var isShowingTimeSheet = false

    /// Indica se o usuário ainda não escolheu um tempo.
    private var isTimeEmpty: Bool {
        hours == 0 && minutes == 0
    }

    /// O botão só funciona com nome, agenda e tempo preenchidos
    /// (e com os dias, quando a agenda for "Diariamente").
    private var canStart: Bool {
        !name.isEmpty
        && schedule != "Selecione como quer definir"
        && !isTimeEmpty
        && (schedule != "Diariamente" || !days.isEmpty)
    }

    // MARK: - Tela
    var body: some View {
        VStack(spacing: 0) {
            // Abelha + título e subtítulo
            VStack(spacing: -20) {
                Image("Beea")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 180)

                VStack(spacing: 2) {
                    Text("Boas-vindas!")
                        .font(.largeTitle)
                        .fontWeight(.black)
                        .foregroundStyle(Color("ViewTitleColor"))

                    Text("Nos conte um pouco sobre você ;)")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color("GeneralTexts").opacity(0.50))
                }
            }
            .padding(.top, 8)

            // Questionário
            VStack(spacing: 26) {
                FormTextField(
                    label: "Como quer ser chamado(a)?",
                    placeholder: "Insira como quer ser chamado(a)",
                    text: $name
                )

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
            .padding(.top, 32)
            .animation(.default, value: schedule)

            Spacer()

            // Botão
            PrimaryButton(title: "Começar") {
                print("Nome: \(name), agenda: \(schedule), tempo: \(hours)h \(minutes)min")
                onFinish()
            }
            .disabled(!canStart)
            .opacity(canStart ? 1 : 0.5)
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(alignment: .top) {
            Image("WelcomeHexagons")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .ignoresSafeArea()
        }
        .background(Color("BackgroundColorView"))
        .sheet(isPresented: $isShowingTimeSheet) {
            TimePickerSheet(title: "Tempo disponível", hours: $hours, minutes: $minutes)
        }
    }

}

#Preview {
    WelcomeView()
}
