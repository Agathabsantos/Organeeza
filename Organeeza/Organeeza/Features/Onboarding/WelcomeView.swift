//
//  WelcomeView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//

import SwiftUI
import SwiftData

/// Tela do primeiro cadastro. Recebe o nome, a quantidade de dias de estudo e o tempo disponível por
/// dia.
///
/// A raiz fornece a view model e conclui o onboarding após o salvamento com
/// `WelcomeView(onBoardingViewModel: model) { didOnboard = true }`.
struct WelcomeView: View {
    @State var onBoardingViewModel: OnboardingViewModel
    @FocusState private var isDaysFocused: Bool
    
    /// O que fazer quando o usuário toca em "Começar".
    var onFinish: () -> Void = {}

    /// Controla o alerta de erro ao salvar o cadastro.
    @State private var showsSaveError = false
    /// Mensagem exibida no alerta de erro.
    @State private var saveErrorMessage = ""

    // MARK: - Valores preenchidos pelo usuário

    @State private var name = ""
    @State private var days = ""
    @State private var hours: Int = 0
    @State private var minutes: Int = 0

    /// Indica se o usuário ainda não escolheu um tempo.
    private var isTimeEmpty: Bool {
        hours == 0 && minutes == 0
    }

    /// O botão só funciona com nome, dias e tempo preenchidos.
    private var canStart: Bool {
        !name.isEmpty && !days.isEmpty && !isTimeEmpty
    }

    // MARK: - Tela
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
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
                            text: $onBoardingViewModel.name
                        )
                        .submitLabel(.next)
                        .onSubmit {
                            isDaysFocused = true
                        }

                        FormTextField(
                            label: "Quer definir seus estudos em quantos dias?",
                            placeholder: "Ex: 30",
                            text: $onBoardingViewModel.days
                        )
                        .keyboardType(.numberPad)
                        .focused($isDaysFocused)
                        // Aceita só números (até 3 dígitos), mesmo se a pessoa colar um texto
                        .onChange(of: onBoardingViewModel.days) { _, newValue in
                            let onlyNumbers = String(newValue.filter(\.isNumber).prefix(3))
                            if onlyNumbers != newValue {
                                onBoardingViewModel.days = onlyNumbers
                            }
                        }

                        FormTimePicker(
                            label: "Qual seu tempo disponível por dia?",
                            placeholder: "Selecione o tempo",
                            hours: $onBoardingViewModel.hours,
                            minutes: $onBoardingViewModel.minutes,
                            wheelHeight: 180
                        )
                    }
                    .padding(.top, 32)

                    Spacer()

                    // Botão
                    PrimaryButton(title: "Começar") {
                        do {
                            try onBoardingViewModel.save()
                            onFinish()
                        } catch {
                            saveErrorMessage = (error as? LocalizedError)?.errorDescription
                                ?? "Confira os dados e tente novamente."
                            showsSaveError = true
                        }
                    }
                    .disabled(!onBoardingViewModel.canStart)
                    .opacity(onBoardingViewModel.canStart ? 1 : 0.5)
                    .padding(.bottom, 16)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.always, axes: .vertical)
        }
        .background(alignment: .top) {
            Image("WelcomeHexagons")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .ignoresSafeArea()
        }
        .background(Color("BackgroundColorView"))
        .safeAreaBar(edge: .bottom, alignment: .trailing) {
            if isDaysFocused {
                KeyboardDoneButton {
                    isDaysFocused = false
                }
            }
        }
        .alert("Não foi possível salvar seu cadastro", isPresented: $showsSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage)
        }
    }

}

#Preview {
    let container = try! ModelContainer(
        for: User.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let repository = UserRepository(context: container.mainContext)

    return WelcomeView(
        onBoardingViewModel: OnboardingViewModel(repository: repository)
    )
}
