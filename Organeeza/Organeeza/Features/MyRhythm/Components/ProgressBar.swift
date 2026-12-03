//
//  ProgressBar.swift
//  Organeeza
//

import SwiftUI

/// Barra de progresso arredondada.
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
