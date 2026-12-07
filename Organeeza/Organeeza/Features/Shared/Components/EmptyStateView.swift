//
//  EmptyStateView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 07/12/26.
//

import SwiftUI

/// Aviso com a mascote, exibido quando uma tela ainda não tem conteúdo.
///
/// Usado nas telas Temas e Meu Ritmo quando nenhum tema foi cadastrado.
///
/// ```swift
/// EmptyStateView(
///     title: "Nenhum tema ainda",
///     message: "Toque no + para adicionar seu primeiro tema."
/// )
/// ```
struct EmptyStateView: View {
    /// Título do aviso.
    let title: String
    /// Texto explicando o que fazer para a tela ter conteúdo.
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            // Mascote
            Image("Beea2")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color("LabelColor"))

                Text(message)
                    .font(.system(size: 15))
                    .foregroundStyle(Color("ViewSubtitleColor"))
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    EmptyStateView(
        title: "Nenhum tema ainda",
        message: "Toque no + para adicionar seu primeiro tema e começar a organizar seus estudos."
    )
    .padding(24)
    .background(Color("BackgroundColorView"))
}
