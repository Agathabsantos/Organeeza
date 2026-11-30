//
//  ObjectivesCoordinatorView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI

/// Raiz da aba Objetivos: conecta a NavigationStack ao Coordinator
struct ObjectivesCoordinatorView: View {
    @State private var coordinator = Coordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ObjectivesView()
                .navigationDestination(for: Route.self) { route in
                    coordinator.view(for: route)
                }
        }
        .sheet(item: $coordinator.sheet) { sheet in
            coordinator.view(for: sheet)
        }
        .environment(coordinator)
    }
}

#Preview {
    ObjectivesCoordinatorView()
}
