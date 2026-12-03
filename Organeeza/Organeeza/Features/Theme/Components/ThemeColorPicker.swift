//
//  ThemeColorPicker.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Fileira de bolinhas para escolher a cor de um tema.
struct ThemeColorPicker: View {
    /// Nome da cor escolhida nos Assets.
    @Binding var selection: String
    @Environment(\.formStyle) private var formStyle

    /// Nomes das cores disponíveis nos Assets.
    private let colors = [
        "LightTerracota",
        "LightYellow",
        "LightOrange",
        "LightGreen",
        "LightCyan"
    ]

    var body: some View {
        HStack {
            ForEach(colors, id: \.self) { color in
                Button {
                    selection = color
                } label: {
                    Circle()
                        .fill(Color(color))
                        .frame(width: 36, height: 36)
                        // Contorno na cor escolhida
                        .overlay(
                            Circle()
                                .stroke(Color("LabelColor"), lineWidth: selection == color ? 3 : 0)
                                .padding(-5)
                        )
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 16)
        .background(formStyle.fieldColor)
        .clipShape(.rect(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(formStyle.borderColor, lineWidth: 1)
        )
    }
}

#Preview {
    VStack {
        ThemeColorPicker(selection: .constant("LightCyan"))
            .padding()
    }
    .background(Color("BackgroundColorView"))
}
