//
//  ThemeProgressCard.swift
//  Organeeza
//

import SwiftUI

/// Card de um tema na lista do Meu Ritmo. Mostra a dificuldade, a próxima avaliação e o avanço até a
/// sugestão de estudo.
///
/// Passe os tempos já formatados e uma fração de progresso. Ao atingir 1, o card exibe o indicador de
/// conclusão. A tela envolve o card em `ThemeActionsMenu` para tratar os gestos.
///
/// ```swift
/// ThemeProgressCard(
///     title: "Física", subtitle: "Prova hoje", studied: "1h",
///     suggested: "2h", progress: 0.5, helpLevel: 3
/// )
/// ```
struct ThemeProgressCard: View {
    let title: String
    let subtitle: String      // ex.: "Sem avaliações" ou "Prova em 3 dias"
    let studied: String
    let suggested: String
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

            let isComplete = progress >= 1
            let status = isComplete ? "Concluído" : "Sugestão: \(suggested)"
            HStack(spacing: 4) {
                Text("Estudado: \(studied) · \(status)")
                if isComplete {
                    Image(systemName: "checkmark.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color("LightTerracota"))
                        .accessibilityHidden(true)
                }
            }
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
        studied: "1h24",
        suggested: "4h",
        progress: 0.35,
        helpLevel: 3
    )
    .padding()
    .background(Color("BackgroundColorView"))
}
