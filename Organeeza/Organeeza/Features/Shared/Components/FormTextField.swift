//
//  FormTextField.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//

import SwiftUI

/// Campo de texto com título em cima, usado nos formulários do app.
///
/// Na tela de boas-vindas ou na edição do perfil, ligue o campo ao texto que será validado no
/// salvamento.
///
/// ```swift
/// FormTextField(label: "Nome", placeholder: "Seu nome", text: $name)
/// ```
struct FormTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    @Environment(\.formStyle) private var formStyle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8){
            Text(label)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color("LabelColor"))
            
            TextField(
                "",
                text: $text,
                prompt: Text(placeholder)
                    .foregroundStyle(Color("PlaceholderColor"))
                    .font(.callout)
            )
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

#Preview {
    VStack(){
        FormTextField(
                label: "Como quer ser chamado(a)?",
                placeholder: "Insira como quer ser chamado(a)",
                text: .constant("")
        )
        .padding()
    }
    .background(Color("BackgroundColorView"))
}
