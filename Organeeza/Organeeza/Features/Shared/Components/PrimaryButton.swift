//
//  PrimaryButton.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//

import SwiftUI

/// Botão de ação principal usado no cadastro e no cronômetro.
///
/// Forneça o título e a ação que a tela deve executar, como em
/// `PrimaryButton(title: "Começar", action: start)`.
struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Color("ButtonTextColor"))
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color("ButtonColor"))
                .clipShape(.capsule)
        }
    }
}


#Preview {
    VStack {
        PrimaryButton(title: "Começar") {
            print("Tocou no botão")
        }
        .padding()
    }
    .background(Color("BackgroundColorView"))
}
