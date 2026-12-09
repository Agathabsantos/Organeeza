//
//  ThemeColorPicker.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Seletor da cor de uma pasta no formulário de tema.
///
/// Use `ThemeColorPicker(selection: $formViewModel.colorKey)` nos campos do formulário. O binding recebe
/// a chave da cor no catálogo de assets.
struct ThemeColorPicker: View {
    /// Nome da cor escolhida nos Assets.
    @Binding var selection: String
    @Environment(\.formStyle) private var formStyle

    static let options: [(key: String, name: String)] = [
        ("LightTerracota", "Terracota"),
        ("LightYellow", "Amarelo"),
        ("LightOrange", "Laranja"),
        ("LightGreen", "Verde"),
        ("LightCyan", "Ciano")
    ]

    var body: some View {
        HStack {
            ForEach(Self.options, id: \.key) { color in
                Button {
                    selection = color.key
                } label: {
                    Circle()
                        .fill(Color(color.key))
                        .frame(width: 36, height: 36)
                        // Contorno na cor escolhida
                        .overlay(
                            Circle()
                                .stroke(Color("LabelColor"), lineWidth: selection == color.key ? 3 : 0)
                                .padding(-5)
                        )
                }
                .accessibilityLabel(color.name)
                .accessibilityAddTraits(selection == color.key ? .isSelected : [])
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
