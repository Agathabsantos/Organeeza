//
//  HoneycombBackground.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 07/12/26.
//

import SwiftUI

/// Fundo decorativo com hexágonos de favo de mel no canto inferior da tela.
///
/// Fica atrás do conteúdo, não responde a toques e é ignorado pelo VoiceOver.
/// As posições horizontais são proporcionais à largura da tela, então o
/// desenho se adapta a iPhones de tamanhos diferentes.
///
/// ```swift
/// ScrollView { ... }
///     .background {
///         HoneycombBackground()
///     }
/// ```
struct HoneycombBackground: View {

    /// Descreve um hexágono do fundo decorativo de Temas.
    ///
    /// Na lista `cells` de `HoneycombBackground`, informe a posição horizontal como fração da largura, além
    /// da distância da base, tamanho, cor e rotação.
    struct Cell: Identifiable {
        let id = UUID()
        /// Posição horizontal, de 0 (esquerda) a 1 (direita).
        let x: CGFloat
        /// Distância do centro do hexágono até a borda de baixo, em pontos.
        let bottom: CGFloat
        /// Largura em pontos. A altura é calculada para manter a proporção.
        let size: CGFloat
        /// Nome da cor no Assets.
        let color: String
        /// Rotação em graus.
        let rotation: Double
    }

    /// Hexágonos que formam o desenho.
    let cells: [Cell] = [
        Cell(x: 0.79, bottom: 310, size: 32,  color: "HoneycombYellow", rotation: 10),
        Cell(x: 0.68, bottom: 255, size: 50,  color: "HoneycombYellow", rotation: -10),
        Cell(x: 0.89, bottom: 235, size: 85,  color: "HoneycombPeach",  rotation: 15),
        Cell(x: 0.86, bottom: 80,  size: 200, color: "HoneycombYellow", rotation: 20),
        Cell(x: 0.37, bottom: 100, size: 50,  color: "HoneycombPeach",  rotation: 10),
        Cell(x: 0.52, bottom: 25,  size: 85,  color: "HoneycombYellow", rotation: -5),
        Cell(x: 0.20, bottom: 5,   size: 100, color: "HoneycombYellow", rotation: 15)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color("BackgroundColorView")

                ForEach(cells) { cell in
                    Hexagon()
                        .fill(Color(cell.color))
                        .frame(width: cell.size, height: cell.size * 0.87)
                        .rotationEffect(.degrees(cell.rotation))
                        .position(
                            x: proxy.size.width * cell.x,
                            y: proxy.size.height - cell.bottom
                        )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

#Preview {
    HoneycombBackground()
}
