//
//  FormSelectField.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Campo com título que, ao ser tocado, abre uma sheet
struct FormSelectField: View {
    let label: String
    let placeholder: String
    let value: String?
    let action: () -> Void
    @Environment(\.formStyle) private var formStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color("LabelColor"))

            Button(action: action) {
                HStack {
                    Text(value ?? placeholder)
                        .font(.callout)
                        .foregroundStyle(Color(value == nil ? "PlaceholderColor" : "LabelColor"))
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .foregroundStyle(Color("PlaceholderColor"))
                        .font(.footnote)
                }
                .padding(.horizontal, 16)
                .frame(height: 40)
                .background(formStyle.fieldColor)
                .clipShape(.capsule)
                .overlay(
                    Capsule()
                        .stroke(formStyle.borderColor, lineWidth: 1)
                )
            }
        }
    }
}

#Preview {
    VStack {
        FormSelectField(
            label: "Qual seu tempo disponível nesse intervalo?",
            placeholder: "Selecione o tempo",
            value: nil
        ) {
            print("Tocou no campo")
        }
        .padding()
    }
    .background(Color("BackgroundColorView"))
}
