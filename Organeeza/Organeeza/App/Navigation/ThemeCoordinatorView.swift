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
    
    var recommendedMinutes: [UUID: Int] = [:]

    var body: some View {
        let repository = ThemeRepository(context: modelContext)
        NavigationStack(path: $coordinator.path) {
            ThemeView(themeViewModel: ThemeViewModel(repository: repository))
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .themeDetail(let theme):
                        coordinator.view(for: route, repository: repository, recommendedMinutes: recommendedMinutes[theme.id] ?? 0)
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
