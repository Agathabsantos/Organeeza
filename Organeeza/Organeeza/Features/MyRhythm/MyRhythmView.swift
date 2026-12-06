//
//  MyRhythmView.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftUI
import SwiftData

/// Aba Meu Ritmo: resumo da semana e temas por prioridade.
struct MyRhythmView: View {
    @Environment(\.modelContext) private var modelContext
    @State var viewModel: MyRhythmViewModel
    /// Controla a sheet "Editar meu Ritmo".
    @State private var isShowingEditProfile = false

    /// Ordem escolhida no botão de filtro.
    @State private var sortOrder = "Prioridade"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Meu Ritmo")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(Color("ViewTitleColor"))
                    Text("Acompanhe seu ritmo")
                        .font(.system(size: 15))
                        .foregroundStyle(Color("ViewSubtitleColor"))
                }

                // Resumo da semana (dados de exemplo)
                RhythmSummaryCard(
                    userName: viewModel.userName,
                    avatar: viewModel.user?.avatar ?? .lightTerracota,
                    days: viewModel.studyDayCount,
                    studiedText: "0h",
                    goalText: "de \(viewModel.formatted(viewModel.totalMinutes))",
                    progress: 0
                ) {
                    isShowingEditProfile = true
                }

                // Título da lista + filtro
                HStack {
                    Text("Por prioridade")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Color("LabelColor"))

                    Spacer()

                    Menu {
                        Picker("Ordenar por", selection: $sortOrder) {
                            Text("Prioridade").tag("Prioridade")
                            Text("Nome").tag("Nome")
                            Text("Data da prova").tag("Data da prova")
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease")
                            .font(.system(size: 20))
                            .foregroundStyle(Color("LabelColor"))
                            .frame(width: 44, height: 44)
                    }
                    .glassEffect(.regular.interactive(), in: .circle)
                    .accessibilityLabel("Ordenar")
                }

                // Temas (dados de exemplo)
                VStack(spacing: 16) {
                    ForEach(viewModel.sortedThemes) { theme in
                        ThemeProgressCard(
                            title: theme.title,
                            subtitle: viewModel.subtitle(for: theme),
                            suggestion: "Sugestão de \(viewModel.formatted(viewModel.suggestedMinutes(for: theme))) de estudo",
                            progress: 0,
                            color: theme.colorKey
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
        .background(Color("BackgroundColorView"))
        .onAppear {
            try? viewModel.load()
        }
        .sheet(isPresented: $isShowingEditProfile, onDismiss: {
            try? viewModel.load()
        }) {
            EditProfileSheet(
                viewModel: EditProfileViewModel(
                    repository: UserRepository(context: modelContext)
                )
            )
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: User.self, Theme.self, Exam.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let context = container.mainContext

    return MyRhythmView(
        viewModel: MyRhythmViewModel(
            userRepository: UserRepository(context: context),
            themeRepository: ThemeRepository(context: context)
        )
    )
    .modelContainer(container)
}
