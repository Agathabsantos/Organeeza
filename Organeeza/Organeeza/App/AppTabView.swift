//
//  AppTabView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 25/11/26.
//

import SwiftUI
import SwiftData

struct AppTabView: View {
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        TabView {
            Tab("Temas", systemImage: "list.clipboard.fill"){
                ThemeCoordinatorView()
            }
            Tab("Meu ritmo", systemImage: "waveform.path.ecg") {
                MyRhythmView(
                    viewModel: MyRhythmViewModel(
                        userRepository: UserRepository(context: modelContext),
                        themeRepository: ThemeRepository(context: modelContext)
                    )
                )
            }
        }
        .tint(Color("ButtonColor"))
    }
}

#Preview {
    AppTabView()
}
