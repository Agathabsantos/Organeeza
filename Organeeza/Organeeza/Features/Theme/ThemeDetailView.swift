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
    
#warning("Adicionar tempo do algoritmo aqui em plannedDuration")
    @State private var timerViewModel = TimerViewModel(plannedDuration: 30 * 60)
    
    @Environment(\.dismiss) private var dismiss
    @State private var showsSaveError = false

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
                        saveStudySession: saveStudySession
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

    // Tema de exemplo
    let theme = try! Theme(title: "Cálculo II", helpLevel: 3, colorKey: "LightCyan")
    container.mainContext.insert(theme)

    let repository = ThemeRepository(context: container.mainContext)
    return NavigationStack {
        ThemeDetailView(formViewModel: ThemeFormViewModel(repository: repository, theme: theme)) { duration in
            try repository.addStudySession(to: theme, duration: duration)
        }
    }
    .modelContainer(container)
}
