//
//  ThemeCoordinatorView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI
import SwiftData

/// Raiz da aba Temas: conecta a NavigationStack ao Coordinator
struct ThemeCoordinatorView: View {
    @State private var coordinator = Coordinator()
    @Environment(\.modelContext) private var modelContext
    
    private func recommendedMinutes(for theme: Theme, repository: ThemeRepository) -> Int {
        do {
            let userRepository = UserRepository(context: modelContext)

            guard let user = try userRepository.fetchProfile() else {
                return 0
            }

            let themes = try repository.fetchAll()

            let feedback = GenerateStudyPlanUseCase().execute(
                user: user,
                themes: themes
            )

            return feedback?.themes.first {
                $0.id == theme.id
            }?.recommendedMinutes ?? 0

        } catch {
            return 0
        }
    }

    var body: some View {
        let repository = ThemeRepository(context: modelContext)
        NavigationStack(path: $coordinator.path) {
            ThemeView(themeViewModel: ThemeViewModel(repository: repository))
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .themeDetail(let theme):
                        coordinator.view(for: route, repository: repository, recommendedMinutes: recommendedMinutes(
                                for: theme,
                                repository: repository
                            )
                        )
                    }
                }
        }
        .sheet(item: $coordinator.sheet) { sheet in
            coordinator.view(for: sheet, repository: repository)
        }
        .environment(coordinator)
    }
}

#Preview {
    ThemeCoordinatorView()
}
