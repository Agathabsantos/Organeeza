//
//  ThemeView.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftUI
import SwiftData

/// Tela inicial da aba Temas, com a lista de temas do usuário.
struct ThemeView: View {
    @Query private var themes: [Theme]
    @Environment(Coordinator.self) private var coordinator

    /// Ordem escolhida no botão de filtro.
    @State private var sortOrder = "Prioridade"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    // Linha 1: título + botões
                    HStack {
                        Text("Temas")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(Color("ViewTitleColor"))
                       
                        Spacer()

                        // Botões na mesma cápsula de vidro
                        HStack(spacing: 20) {
                            Button("Novo tema", systemImage: "plus") {
                                coordinator.present(.newTheme)
                            }

                            Menu("Ordenar", systemImage: "line.3.horizontal.decrease") {
                                Picker("Ordenar por", selection: $sortOrder) {
                                    Text("Prioridade").tag("Prioridade")
                                    Text("Nome").tag("Nome")
                                    Text("Data da prova").tag("Data da prova")
                                }
                            }
                        }
                        .labelStyle(.iconOnly)
                        .font(.title3)
                        .foregroundStyle(Color("LabelColor"))
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    }

                    // Linha 2: subtítulo com a largura toda
                    Text("Veja os temas que compõem sua rotina.")
                        .font(.subheadline)
                        .foregroundStyle(Color("ViewSubtitleColor"))
                        .lineLimit(1)
                        .padding(.top, 2)
                }

                VStack {
                    // pastas
                    ForEach(themes) { theme in
                        Button(theme.title) {
                            coordinator.push(.themeDetail(theme))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
        }
        .background(Color("BackgroundColorView"))
        .toolbar(.hidden, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        ThemeView()
    }
    .environment(Coordinator())
    .modelContainer(for: Theme.self, inMemory: true)
}
