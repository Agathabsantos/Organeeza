//
//  DifficultyPicker.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Lista para escolher a dificuldade de um tema (1 = mais fácil, 5 = mais difícil).
///
/// Em `ThemeFormFields`, passe um binding para o nível de ajuda, do tipo `Int?`. Por exemplo, use
/// `DifficultyPicker(selection: $selectedLevel)` com um estado opcional da tela.
struct DifficultyPicker: View {
    @Binding var selection: Int?
    @Environment(\.formStyle) private var formStyle

    /// Textos de cada nível, do mais fácil ao mais difícil.
    static let options = [
        "Tiro de letra!",
        "Tenho um bom domínio",
        "Tenho algumas dúvidas",
        "Tenho bastante dificuldade",
        "Não sei nada sobre esse tema"
    ]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Self.options.indices, id: \.self) { index in
                let level = index + 1

                Button {
                    selection = level
                } label: {
                    HStack(spacing: 16) {
                        // Selecionado: carinha da abelha. Senão: bolinha.
                        if let difficulty = DifficultyLevel(rawValue: level) {
                            Image(difficulty.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 44, height: 44)
                                .accessibilityHidden(true)
                        
                        } else {
                            Circle()
                                .fill(Color("LightOrange"))
                                .frame(width: 32, height: 32)
                                .frame(width: 44, height: 44)
                        }

                        Text(Self.options[index])
                            .foregroundStyle(Color("LabelColor"))
                            .font(.callout)
                            .fontWeight(.medium)

                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 58)
                    .overlay {
                        if selection == level {
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(Color("ButtonColor"), lineWidth: 2)
                                .padding(3)
                        }
                    }
                    .contentShape(.rect)
                }

                // Linha divisória entre as opções
                if level < Self.options.count {
                    Divider()
                        .overlay(Color("TextFieldColorBorderSheet"))
                }
            }
        }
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
        DifficultyPicker(selection: .constant(5))
            .padding()
    }
    .background(Color("BackgroundColorView"))
}
