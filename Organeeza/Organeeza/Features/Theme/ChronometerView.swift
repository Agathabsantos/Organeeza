//
//  ChronometerView.swift
//  Organeeza
//

import SwiftUI
import Combine

/// Aba Cronômetro do detalhe do tema.
///
/// Mostra um anel de progresso com o tempo da sessão e os botões
/// para iniciar, pausar, encerrar ou inserir tempo manualmente.
struct ChronometerView: View {
    /// Nome da cor do tema nos Assets (usada no anel).
    let color: String
    let timerViewModel: TimerViewModel

    /// Tempo que preenche o anel inteiro, em segundos (1 hora).
    var goal: Int = 3600

    // MARK: - Estado do cronômetro

    @State private var elapsed = 0          // segundos contados
    @State private var isRunning = false    // está contando agora?

    // MARK: - Sheets e alertas

    @State private var isShowingManualTime = false
    @State private var isShowingEndAlert = false
    @State private var manualHours = 0
    @State private var manualMinutes = 0

    /// Dispara a cada 1 segundo.
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    /// O cronômetro já foi iniciado (contando ou pausado)?
    private var hasStarted: Bool {
        elapsed > 0 || isRunning
    }

    /// Tempo no formato 00:00:00.
    private var timeText: String {
        let hours = elapsed / 3600
        let minutes = (elapsed % 3600) / 60
        let seconds = elapsed % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    /// Quanto do anel está preenchido (de 0 a 1).
    private var progress: Double {
        min(Double(elapsed) / Double(goal), 1)
    }

    // MARK: - Tela

    var body: some View {
        VStack(spacing: 40) {
            // Anel com o tempo no meio
            ZStack {
                Circle()
                    .stroke(Color("ProgressbarBackgroundColor"), lineWidth: 16)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color(color), style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear, value: progress)

                Text(timeText)
                    .font(.system(size: 52, weight: .light))
                    .monospacedDigit()
                    .foregroundStyle(Color("LabelColor"))
            }
            .frame(width: 300, height: 300)
            .padding(.top, 8)

            // Botões: mudam se o cronômetro já começou
            if hasStarted {
                HStack(spacing: 48) {
                    CircleActionButton(title: "Encerrar", systemImage: "xmark") {
                        isRunning = false
                        isShowingEndAlert = true
                    }

                    CircleActionButton(
                        title: isRunning ? "Pausar" : "Continuar",
                        systemImage: isRunning ? "pause.fill" : "play.fill",
                        isPrimary: true
                    ) {
                        isRunning.toggle()
                    }
                }
            } else {
                VStack(spacing: 16) {
                    PrimaryButton(title: "Iniciar") {
                        isRunning = true
                    }

                    SecondaryButton(title: "Inserir tempo manualmente") {
                        isShowingManualTime = true
                    }
                }
                .padding(.top, 30)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.default, value: hasStarted)
        // Conta 1 segundo, só se estiver rodando
        .onReceive(timer) { _ in
            if isRunning {
                elapsed += 1
            }
        }
        // Sheet de tempo manual
        .sheet(isPresented: $isShowingManualTime) {
            TimePickerSheet(
                title: "Inserir tempo manualmente",
                hours: $manualHours,
                minutes: $manualMinutes
            )
        }
        // Alerta ao encerrar
        .alert("O estudo foi proveitoso?", isPresented: $isShowingEndAlert) {
            Button("Não") { resetTimer() }
            Button("Sim") { resetTimer() }
        } message: {
            Text("Sua resposta ajusta o tempo sugerido para este tema.")
        }
        // Botões do alerta em preto (claro) e branco (escuro)
        .tint(.primary)
    }

    /// Zera o cronômetro (próximo passo: salvar a sessão antes).
    private func resetTimer() {
        isRunning = false
        elapsed = 0
    }
}

#Preview {
    ChronometerView(color: "LightCyan", timerViewModel: TimerViewModel(plannedDuration: 30 * 60))
        .padding(24)
        .frame(maxHeight: .infinity)
        .background(Color("BackgroundColorView"))
}
