//
//  FormPicker.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//

import SwiftUI

/// Campo de seleção com título em cima, usado nos formulários do app.
///
/// Use em formulários com opções fixas. O estado da tela guarda o texto selecionado, que deve
/// corresponder a uma das opções.
///
/// ```swift
/// FormPicker(label: "Agenda", options: ["Semanalmente", "Por dias"], selection: $schedule)
/// ```
struct FormPicker: View {
    let label: String
    let options: [String]
    @Binding var selection: String
    @Environment(\.formStyle) private var formStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color("LabelColor"))

            Menu {
                Picker(label, selection: $selection) {
                    ForEach(options, id: \.self) { option in
                        Text(option)
                    }
                }
            } label: {
                HStack {
                    Text(selection)
                        .font(.callout)
                        .foregroundStyle(Color("PlaceholderColor"))
                        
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
        FormPicker(
            label: "Como quer definir sua agenda de estudos?",
            options: ["Semanalmente", "Por dias"],
            selection: .constant("Semanalmente")
        )
        .padding()
    }
    .background(Color("BackgroundColorView"))
}
