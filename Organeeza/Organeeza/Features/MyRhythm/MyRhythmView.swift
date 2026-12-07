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
    @State private var showsTips = false
    @Environment(\.modelContext) private var modelContext
    @State var viewModel: MyRhythmViewModel
    @State private var coordinator = Coordinator()
    /// Controla a sheet "Editar meu Ritmo".
    @State private var isShowingEditProfile = false
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            dashboard
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .themeDetail(let theme):
                        coordinator.view(for: route, repository: ThemeRepository(context: modelContext), recommendedMinutes: viewModel.suggestedMinutes(for: theme)
                        )
                    }
                }
        }
    }
    
    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Meu Ritmo")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(Color("ViewTitleColor"))
                        
                        Spacer()
                        
                        Button("Dicas", systemImage: "questionmark.circle") {
                            showsTips = true
                        }
                        .labelStyle(.iconOnly)
                        .font(.system(size: 20))
                        .foregroundStyle(Color("LabelColor"))
                        .frame(width: 44, height: 44)
                        .glassEffect(.regular.interactive(), in: .circle)
                        .popover(isPresented: $showsTips) {
                            TipsPopover(tips: ScreenTip.rhythmTips)
                        }
                    }
                    
                    Text("Acompanhe seu ritmo")
                        .font(.system(size: 15))
                        .foregroundStyle(Color("ViewSubtitleColor"))
                }
                
                // Resumo da semana (dados de exemplo)
                RhythmSummaryCard(
                    userName: viewModel.userName,
                    avatar: viewModel.user?.avatar ?? .lightTerracota,
                    days: viewModel.studyDayCount,
                    studiedText: viewModel.formatted(viewModel.totalStudiedMinutes),
                    goalText: "de \(viewModel.formatted(viewModel.totalMinutes))",
                    progress: viewModel.totalProgress
                ) {
                    isShowingEditProfile = true
                }
                
                if viewModel.themes.isEmpty {
                    EmptyStateView(
                        title: "Nenhum tema para acompanhar",
                        message: "Adicione temas na aba Temas para ver aqui quanto estudar em cada um."
                    )
                    .padding(.top, 40)
                } else {
                    // Título da lista + filtro
                    HStack {
                        Text("Por \(viewModel.sortOrder.lowercased())")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Color("LabelColor"))
                        
                        Spacer()
                        
                        Menu {
                            Picker("Ordenar por", selection: $viewModel.sortOrder) {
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
                            let studied = viewModel.formatted(viewModel.studiedMinutes(for: theme))
                            let suggested = viewModel.formatted(viewModel.suggestedMinutes(for: theme))
                            NavigationLink(value: Route.themeDetail(theme)) {
                                ThemeProgressCard(
                                    title: theme.title,
                                    subtitle: viewModel.subtitle(for: theme),
                                    suggestion: "Estudado: \(studied) · Sugestão: \(suggested)",
                                    progress: viewModel.progress(for: theme),
                                    helpLevel: theme.helpLevel
                                )
                                .contentShape(Rectangle())
                            }
                        }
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

