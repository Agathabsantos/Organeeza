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
    let theme: Theme

    /// Abas do segmented control.
    enum DetailTab: String, CaseIterable {
        case theme = "Tema"
        case chronometer = "Cronômetro"
    }

    @State private var selectedTab: DetailTab = .theme

    // MARK: - Valores da tela (só visual, por enquanto)
    // Depois, preencher com os dados do `theme` e salvar pelo ViewModel.

    @State private var name = "Cálculo II"
    @State private var hasExams = false
    @State private var exams = [ExamDraft()]
    @State private var difficulty: Int? = nil
    @State private var color = "LightCyan"

    // MARK: - Tela

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Título com a bolinha da cor do tema
                HStack(spacing: 12) {
                    Circle()
                        .fill(Color(color))
                        .frame(width: 24, height: 24)

                    Text(name)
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
                    VStack(alignment: .leading, spacing: 24) {
                        FormTextField(
                            label: "Nome do tema",
                            placeholder: "Insira o nome do seu tema",
                            text: $name
                        )

                        FormExamsCard(hasExams: $hasExams, exams: $exams)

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

                            DifficultyPicker(selection: $difficulty)
                        }

                        // Cor
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Cor do tema")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(Color("LabelColor"))

                            ThemeColorPicker(selection: $color)
                        }
                    }

                case .chronometer:
                    Spacer()
                    ChronometerView(color: color)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color("BackgroundColorView"))
        .navigationBarTitleDisplayMode(.inline)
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

    return NavigationStack {
        ThemeDetailView(theme: theme)
    }
    .modelContainer(container)
}
