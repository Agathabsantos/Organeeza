//
//  MyRhythmView.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftUI

/// Aba Meu Ritmo: resumo da semana e temas por prioridade.
struct MyRhythmView: View {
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
                    userName: "Usuário",
                    days: 16,
                    studiedText: "3h40",
                    goalText: "de 10h",
                    progress: 0.8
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
                    ThemeProgressCard(
                        title: "Cálculo II",
                        subtitle: "Sem avaliações",
                        suggestion: "Sugestão de 4h de estudo",
                        progress: 0.35,
                        color: "LightTerracota"
                    )

                    ThemeProgressCard(
                        title: "Matemática Discreta",
                        subtitle: "Sem avaliações",
                        suggestion: "Sugestão de 4h de estudo",
                        progress: 0.35,
                        color: "LightTerracota"
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
            .padding(.bottom, 24)
        }
        .background(Color("BackgroundColorView"))
        .sheet(isPresented: $isShowingEditProfile) {
            EditProfileSheet()
        }
    }
}

#Preview {
    MyRhythmView()
}
