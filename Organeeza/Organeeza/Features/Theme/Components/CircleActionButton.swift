//
//  CircleActionButton.swift
//  Organeeza
//

import SwiftUI

/// Botão circular de ação do cronômetro, com símbolo e legenda.
///
/// Use
/// `CircleActionButton(title: "Reiniciar", systemImage: "arrow.counterclockwise") { isShowingResetAlert = true }`
/// para pedir confirmação antes do reinício.
struct CircleActionButton: View {
    let title: String
    let systemImage: String
    /// `true` para o botão principal (fundo terracota).
    var isPrimary = false
    let action: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Button(action: action) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(isPrimary ? Color("ButtonTextColor") : Color("ButtonColor"))
                    .frame(width: 56, height: 56)
                    .background(
                        isPrimary ? Color("ButtonColor") : Color("ManualInsertButtonColor"),
                        in: .circle
                    )
                    .overlay(
                        Circle()
                            .stroke(Color("ManualInsertButtonBorderColor"), lineWidth: isPrimary ? 0 : 1)
                    )
            }

            Text(title)
                .font(.caption)
                .foregroundStyle(Color("ViewSubtitleColor"))
        }
    }
}

#Preview {
    HStack(spacing: 48) {
        CircleActionButton(title: "Reiniciar", systemImage: "arrow.counterclockwise") { }
        CircleActionButton(title: "Pausar", systemImage: "pause.fill", isPrimary: true) { }
    }
    .padding()
    .background(Color("BackgroundColorView"))
}
