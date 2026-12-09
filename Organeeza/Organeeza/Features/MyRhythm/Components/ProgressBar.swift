//
//  ProgressBar.swift
//  Organeeza
//

import SwiftUI

/// Barra de progresso dos cards de resumo e de tema do Meu Ritmo.
///
/// Passe a fração estudada entre 0 e 1. Por exemplo, `ProgressBar(progress: 0.5, height: 10)` preenche
/// metade da barra.
struct ProgressBar: View {
    /// Quanto está preenchido, de 0 a 1.
    let progress: Double
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color("ProgressBarColor"))

                Capsule()
                    .fill(Color("LightTerracota"))
                    .frame(width: geo.size.width * min(max(progress, 0), 1))
            }
        }
        .frame(height: height)
    }
}

#Preview {
    ProgressBar(progress: 0.37)
        .padding()
}
