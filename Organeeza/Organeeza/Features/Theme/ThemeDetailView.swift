//
//  ThemeDetailView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI
import SwiftData

/// Detalhe de um tema, com edição sob demanda e acesso ao cronômetro.
///
/// Para abrir esta tela em Temas ou Meu Ritmo, use `coordinator.push(.themeDetail(theme))`. O
/// coordenador injeta o tema, os minutos recomendados e as ações que salvam o relógio e as sessões no
/// repositório.
struct ThemeDetailView: View {
    @State var formViewModel: ThemeFormViewModel
    @State private var timerViewModel: TimerViewModel
    
    let theme: Theme
    let recommendedMinutes: Int
    let saveStudySession: (TimeInterval, StudySessionSource) throws -> Void
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.formStyle) private var formStyle
    @State private var showsEditForm = false
    
    init(
        formViewModel: ThemeFormViewModel,
        theme: Theme,
        recommendedMinutes: Int,
        saveTimerState: @escaping (TimeInterval, Date?) throws -> Void,
        saveStudySession: @escaping (TimeInterval, StudySessionSource) throws -> Void
    ) {
        self._formViewModel = State(initialValue: formViewModel)
        self.theme = theme
        self.recommendedMinutes = recommendedMinutes
        self.saveStudySession = saveStudySession
        
        let plannedDuration = TimeInterval(recommendedMinutes) * 60
        
        self._timerViewModel = State(
            initialValue: TimerViewModel(
                theme: theme,
                plannedDuration: plannedDuration,
                saveTimerState: saveTimerState
            )
        )
    }
    
    /// Identifica a seção exibida no detalhe do tema.
    ///
    /// O seletor escreve em `selectedTab`. Use `.theme` para os dados da matéria e `.chronometer` para a
    /// sessão de estudo.
    enum DetailTab: String, CaseIterable {
        case theme = "Tema"
        case chronometer = "Cronômetro"
    }
    
    @State private var selectedTab: DetailTab = .theme

  /// Controla o popover de dicas da aba Cronômetro.
    @State private var isShowingChronometerTips = false

    // MARK: - Tela
    
    var body: some View {
        ZStack {
            if formViewModel.isEditing {
                detailContent
            }
        }
        .sheet(isPresented: $showsEditForm, onDismiss: {
            if !formViewModel.isEditing { dismiss() }
        }) {
            ThemeFormView(formViewModel: formViewModel)
        }
    }
    
    private var detailContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Título com a bolinha da cor do tema
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(theme.colorKey))
                        .frame(width: 24, height: 24)
                    
                    Text(theme.title)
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
                    savedThemeDetails
                    
                case .chronometer:
                    Spacer()
                    ChronometerView(
                        color: theme.colorKey,
                        timerViewModel: timerViewModel,
                        saveStudySession: saveStudySession
                    )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color("BackgroundColorView"))
        .onChange(of: recommendedMinutes, initial: true) { _, minutes in
            timerViewModel.plannedDuration = TimeInterval(minutes) * 60
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if selectedTab == .theme {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Editar", systemImage: "pencil") {
                        formViewModel.reloadSavedTheme()
                        showsEditForm = true
                    }
                    .labelStyle(.iconOnly)
                    .tint(.primary)
                }
            } else {
                // Dicas sobre o tempo do cronômetro, no mesmo lugar do botão Editar
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Dicas", systemImage: "questionmark.circle") {
                        isShowingChronometerTips = true
                    }
                    .labelStyle(.iconOnly)
                    .tint(.primary)
                    .popover(isPresented: $isShowingChronometerTips, attachmentAnchor: .point(.bottomLeading), arrowEdge: .top) {
                        TipsPopover(tips: ScreenTip.chronometerTips)
                    }
                }
            }
        }
        .animation(.default, value: selectedTab)
    }
    
    private var savedThemeDetails: some View {
        VStack(alignment: .leading, spacing: 24) {
            detailCard("Avaliações ou demandas") {
                if theme.exams.isEmpty {
                    Text("Nenhuma avaliação ou demanda.")
                        .foregroundStyle(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(theme.exams) { exam in
                            LabeledContent(exam.title) {
                                Text(exam.date.formatted(FormExamsCard.shortDate))
                                    .monospacedDigit()
                                    .fixedSize()
                            }
                            if exam != theme.exams.last {
                                Divider()
                            }
                        }
                    }
                }
            }
            
            detailCard("Dificuldade") {
                if let difficulty = DifficultyLevel(rawValue: theme.helpLevel) {
                    HStack(spacing: 12) {
                        Image(difficulty.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 36, height: 36)
                            .accessibilityHidden(true)
                        Text(DifficultyPicker.options[theme.helpLevel - 1])
                    }
                } else {
                    Text("Não informada")
                }
            }
            
            detailCard("Cor do tema") {
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(theme.colorKey))
                        .frame(width: 24, height: 24)
                    Text(ThemeColorPicker.options.first { $0.key == theme.colorKey }?.name ?? "Personalizada")
                }
            }
        }
    }
    
    private func detailCard(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.callout.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            content()
                .font(.callout)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(formStyle.fieldColor, in: .rect(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(formStyle.borderColor)
                }
        }
        .foregroundStyle(Color("LabelColor"))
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
                        saveTimerState: { accumulatedTime, startedAt in
            try repository.saveTimerState(
                for: theme,
                accumulatedTime: accumulatedTime,
                startedAt: startedAt
            )
        },
                        saveStudySession: { duration, source in
            try repository.addStudySession(
                to: theme,
                duration: duration, source: source
            )
        }
        )
    }
    .modelContainer(container)
}
