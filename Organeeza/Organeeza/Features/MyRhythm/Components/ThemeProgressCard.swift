//
//  ThemeProgressCard.swift
//  Organeeza
//

import SwiftUI

/// Card de um tema na lista "Por prioridade" do Meu Ritmo.
struct ThemeProgressCard: View {
    let title: String
    let subtitle: String      // ex.: "Sem avaliações" ou "Prova em 3 dias"
    let suggestion: String    // ex.: "Sugestão de 4h de estudo"
    let progress: Double      // de 0 a 1
    /// Nome da cor do tema nos Assets.
    let helpLevel: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color("TitleCard"))
                Text(subtitle)
                    .font(.system(size: 15))
                    .foregroundStyle(Color("SubtitleCards"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // Espaço para a carinha não ficar em cima do texto
            .padding(.trailing, 60)
            // Carinha da dificuldade, com a mesma altura do título + subtítulo
            .overlay(alignment: .trailing) {
                if let difficulty = DifficultyLevel(rawValue: helpLevel) {
                    Image(difficulty.imageName)
                        .resizable()
                        .scaledToFit()
                        .clipShape(.circle)
                        .overlay {
                            Circle()
                                .strokeBorder(Color("LightTerracota"), lineWidth: 2)
                        }
                        .accessibilityLabel("Dificuldade \(helpLevel) de 5")
                }
            }

            ProgressBar(progress: progress, height: 8)

            Text(suggestion)
                .font(.system(size: 13))
                .foregroundStyle(Color("TitleCard"))
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 18)
        // Favos de mel decorativos
        .background(alignment: .trailing) {
            ZStack {
                Hexagon()
                    .fill(Color("ObjCardHoneyCombCellColor2"))
                    .frame(width: 110, height: 96)
                    .offset(x: 30, y: 30)
                Hexagon()
                    .fill(Color("ObjCardHoneyCombCellColor1"))
                    .frame(width: 34, height: 30)
                    .offset(x: -20, y: -20)
                Hexagon()
                    .fill(Color("ObjCardHoneyCombCellColor1"))
                    .frame(width: 34, height: 30)
                    .offset(x: -60, y: 24)
            }
        }
        .background(Color("ObjectiveCardBackground"))
        .clipShape(.rect(cornerRadius: 28))
    }
}

#Preview {
    ThemeProgressCard(
        title: "Cálculo II",
        subtitle: "Sem avaliações",
        suggestion: "Sugestão de 4h de estudo",
        progress: 0.35,
        helpLevel: 3
    )
    .padding()
    .background(Color("BackgroundColorView"))
}
