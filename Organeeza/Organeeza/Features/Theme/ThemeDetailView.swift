//
//  ThemeDetailView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI
import SwiftData

/// Detalhe de um tema, com as abas Tema (edição) e Cronômetro.
struct ThemeDetailView: View {
    @State var formViewModel: ThemeFormViewModel
    let saveStudySession: (TimeInterval) throws -> Void
    let recommendedMinutes: Int
    let theme: Theme
    let saveTimerState: (TimeInterval, Date?, TimeInterval) throws -> Void
    @State private var timerViewModel: TimerViewModel
    
    @Environment(\.dismiss) private var dismiss
    @State private var showsSaveError = false

    init(formViewModel: ThemeFormViewModel, theme: Theme, recommendedMinutes: Int, saveTimerState: @escaping (TimeInterval, Date?, TimeInterval) throws -> Void,
        saveStudySession: @escaping (TimeInterval) throws -> Void
    ) {
        self._formViewModel = State(initialValue: formViewModel)
        self.theme = theme
        self.recommendedMinutes = recommendedMinutes
        self.saveTimerState = saveTimerState
        self.saveStudySession = saveStudySession

        let plannedDuration = theme.timerPlannedDuration
            ?? TimeInterval(recommendedMinutes * 60)

        let accumulatedTime = theme.timerAccumulatedTime ?? 0

        self._timerViewModel = State(
            initialValue: TimerViewModel(
                plannedDuration: plannedDuration,
                accumulatedTime: accumulatedTime,
                startedAt: theme.timerStartedAt
            )
        )
    }
    
    /// Abas do segmented control.
    enum DetailTab: String, CaseIterable {
        case theme = "Tema"
        case chronometer = "Cronômetro"
    }

    @State private var selectedTab: DetailTab = .theme

    // MARK: - Tela

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Título com a bolinha da cor do tema
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(formViewModel.colorKey))
                        .frame(width: 24, height: 24)

                    Text(formViewModel.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(Color("ViewTitleColor"))
                }

                // Abas: Tema | Cronômetro
                Picker("Aba", selection: $selectedTab) {
                    ForEach(DetailTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue)
                    }
                }
                .pickerStyle(.segmented)

                // Conteúdo da aba escolhida
                switch selectedTab {
                case .theme:
                    ThemeFormFields(formViewModel: formViewModel, onDeleted: { dismiss() })

                case .chronometer:
                    Spacer()
                    ChronometerView(
                        color: formViewModel.colorKey,
                        timerViewModel: timerViewModel,
                        saveStudySession: saveStudySession,
                        saveTimerState: saveTimerState
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color("BackgroundColorView"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if selectedTab == .theme {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        do {
                            try formViewModel.save()
                            dismiss()
                        } catch {
                            showsSaveError = true
                        }
                    }
                    .disabled(!formViewModel.canSave)
                }
            }
        }
        .alert("Não foi possível salvar o tema.", isPresented: $showsSaveError) {
            Button("OK", role: .cancel) {}
        }
        .animation(.default, value: selectedTab)
    }
}


#Preview {
    let container = try! ModelContainer(
        for: Theme.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    let theme = try! Theme(
        title: "Cálculo II",
        helpLevel: 3,
        colorKey: "LightCyan"
    )

    container.mainContext.insert(theme)

    let repository = ThemeRepository(context: container.mainContext)

    return NavigationStack {
        ThemeDetailView(formViewModel: ThemeFormViewModel(repository: repository,theme: theme),
            theme: theme,
            recommendedMinutes: 90,
            saveTimerState: { accumulatedTime, startedAt, plannedDuration in
                try repository.saveTimerState(
                    for: theme,
                    accumulatedTime: accumulatedTime,
                    startedAt: startedAt,
                    plannedDuration: plannedDuration
                )
            },
            saveStudySession: { duration in
                try repository.addStudySession(
                    to: theme,
                    duration: duration
                )
            }
        )
    }
    .modelContainer(container)
}
