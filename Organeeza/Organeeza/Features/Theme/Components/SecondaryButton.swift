//
//  SecondaryButton.swift
//  Organeeza
//

import SwiftUI

/// Botão para ações secundárias da tela do cronômetro.
///
/// Use `SecondaryButton(title: "Salvar sessão", action: finishSession)`. A tela fornece a ação de
/// persistência ou de apresentação.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color("ButtonColor"))
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color("ManualInsertButtonColor"))
                .clipShape(.capsule)
                .overlay(
                    Capsule()
                        .stroke(Color("ManualInsertButtonBorderColor"), lineWidth: 1)
                )
        }
    }
}

#Preview {
    VStack {
        SecondaryButton(title: "Inserir tempo manualmente") { }
            .padding()
    }
    .background(Color("BackgroundColorView"))
}
