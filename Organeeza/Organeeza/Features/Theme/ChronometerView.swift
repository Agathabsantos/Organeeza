//
//  ChronometerView.swift
//  Organeeza
//

import SwiftUI

/// Aba Cronômetro do detalhe do tema.
///
/// Mostra um anel de progresso com o tempo da sessão e os botões
/// para iniciar, pausar, reiniciar, salvar ou inserir tempo manualmente.
struct ChronometerView: View {
    /// Nome da cor do tema nos Assets (usada no anel).
    let color: String
    let timerViewModel: TimerViewModel
    let saveStudySession: (TimeInterval, StudySessionSource) throws -> Void
    let saveTimerState: (TimeInterval, Date?) throws -> Void
    
    // MARK: - Sheets e alertas
    
    @State private var isShowingManualTime = false
    @State private var isShowingResetAlert = false
    @State private var showsTimerError = false
    @State private var timerErrorMessage = ""
    @State private var manualHours = 0
    @State private var manualMinutes = 0
    
    private var hasStarted: Bool {
        timerViewModel.isRunning || timerViewModel.accumulatedTime > 0
    }
    
    private func timeText(_ remaining: TimeInterval) -> String {
        let totalSeconds = Int(remaining.rounded(.up))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
    
    private func persistTimerState() {
        do {
            try saveTimerState(
                timerViewModel.accumulatedTime,
                timerViewModel.startedAt
            )
        } catch {
            timerErrorMessage = "Não foi possível guardar o estado do cronômetro."
            showsTimerError = true
        }
    }
    
    // MARK: - Tela
    
    var body: some View {
        VStack(spacing: 40) {
            // Anel com o tempo no meio
            TimelineView(.animation(minimumInterval: 1, paused: !timerViewModel.isRunning)) { _ in
                let remaining = timerViewModel.remainingTime()
                let goal = timerViewModel.plannedDuration
                let progress = goal > 0 ? max(0, 1 - remaining / goal) : 0
                
                ZStack {
                    Circle()
                        .stroke(Color("ProgressbarBackgroundColor"), lineWidth: 16)
                    
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color(color), style: StrokeStyle(lineWidth: 16, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.linear, value: progress)
                    
                    VStack(spacing: 8) {
                        Text(timeText(remaining))
                            .font(.system(size: 52, weight: .light))
                            .monospacedDigit()
                            .foregroundStyle(Color("LabelColor"))

                        // Tempo total planejado para a sessão (ex.: "de 4h30min")
                        Text("de \(StudyTimeFormatter.format(Int(goal / 60)))")
                            .font(.system(size: 20))
                            .foregroundStyle(Color("ViewSubtitleColor"))
                    }
                }
            }
            .frame(width: 300, height: 300)
            .padding(.top, 8)
            
            // Botões: mudam se o cronômetro já começou
            if hasStarted {
                HStack(spacing: 48) {
                    CircleActionButton(title: "Reiniciar", systemImage: "arrow.counterclockwise") {
                        isShowingResetAlert = true
                    }
                    
                    CircleActionButton(
                        title: timerViewModel.isRunning ? "Pausar" : "Continuar",
                        systemImage: timerViewModel.isRunning ? "pause.fill" : "play.fill",
                        isPrimary: true
                    ) {
                        if timerViewModel.isRunning {
                            timerViewModel.pause()
                            persistTimerState()
                        } else {
                            timerViewModel.start()
                            persistTimerState()
                        }
                    }
                }
                if !timerViewModel.isRunning {
                    SecondaryButton(title: "Salvar sessão", action: finishSession)
                }
            } else {
                VStack(spacing: 16) {
                    PrimaryButton(title: "Iniciar") {
                        timerViewModel.start()
                        persistTimerState()
                    }
                    
                    SecondaryButton(title: "Inserir tempo manualmente") {
                        manualHours = 0
                        manualMinutes = 0
                        isShowingManualTime = true
                    }
                }
                .padding(.top, 30)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.default, value: hasStarted)
        // Sheet de tempo manual
        .sheet(isPresented: $isShowingManualTime) {
            TimePickerSheet(
                title: "Inserir tempo manualmente",
                hours: $manualHours,
                minutes: $manualMinutes,
                onConfirm: { duration in try saveStudySession(duration, .manual) }
            )
        }
        .alert("Tem certeza de que deseja reiniciar o cronômetro?", isPresented: $isShowingResetAlert) {
            Button("Cancelar", role: .cancel) {}
            Button("Reiniciar", role: .destructive, action: resetSession)
        } message: {
            Text("Você perderá o tempo de estudo desta sessão. As horas já salvas no histórico serão preservadas.")
        }
        .alert("Não foi possível concluir a ação", isPresented: $showsTimerError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(timerErrorMessage)
        }
        // Botões do alerta em preto (claro) e branco (escuro)
        .tint(.primary)
    }
    
    private func resetSession() {
        do {
            try saveTimerState(0, nil)
            timerViewModel.reset()
        } catch {
            timerErrorMessage = "Não foi possível reiniciar o cronômetro. Tente novamente."
            showsTimerError = true
        }
    }

    private func finishSession() {
        timerViewModel.pause()
        do {
            try saveStudySession(timerViewModel.elapsedTime(), .timer)
            timerViewModel.reset()
        } catch {
            timerErrorMessage = "Seu tempo está pausado. Toque em Salvar sessão para tentar novamente."
            showsTimerError = true
        }
    }
    
}
