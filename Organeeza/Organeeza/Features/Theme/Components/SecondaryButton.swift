//
//  SecondaryButton.swift
//  Organeeza
//

import SwiftUI

/// Botão secundário do app: fundo claro, borda e texto terracota.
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
