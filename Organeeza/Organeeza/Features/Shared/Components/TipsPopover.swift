//
//  TipsPopover.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 07/12/26.
//

import SwiftUI

/// Card de dicas com navegação entre "Anterior" e "Próxima dica".
///
/// Apresente `TipsPopover(tips: ScreenTip.themeTips)` no popover de ajuda da aba Temas. A lista precisa
/// conter pelo menos uma dica, pois o componente lê o primeiro item na abertura.
struct TipsPopover: View {
    let tips: [ScreenTip]
    @State private var index = 0
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let tip = tips[index]
        let isLast = index == tips.count - 1

        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Dica \(index + 1) de \(tips.count)")
                    .font(.system(size: 13, weight: .medium))
                    // Mesma cor do texto, mais suave: fica legível no vidro nos dois modos
                    .foregroundStyle(Color("LabelColor").opacity(0.6))
                Spacer()
                Button("Fechar", systemImage: "xmark") { dismiss() }
                    .labelStyle(.iconOnly)
                    .font(.system(size: 17))
                    .foregroundStyle(Color("LabelColor"))
            }

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: tip.icon)
                Text(tip.title)
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color("LabelColor"))

            Text(tip.message)
                .font(.system(size: 15))
                .foregroundStyle(Color("LabelColor"))
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                if index > 0 {
                    Button("Anterior") { withAnimation { index -= 1 } }
                        .buttonStyle(.bordered)
                        .tint(Color("LabelColor"))
                }
                Spacer()
                Button(isLast ? "Entendi" : "Próxima dica") {
                    if isLast { dismiss() } else { withAnimation { index += 1 } }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color("ButtonColor"))
                .foregroundStyle(Color("ButtonTextColor"))
            }
            .font(.system(size: 15, weight: .medium))
            .buttonBorderShape(.capsule)
        }
        .padding(20)
        .frame(width: 300)
        .presentationCompactAdaptation(.popover)
    }
}

#Preview {
    TipsPopover(tips: ScreenTip.themeTips)
}
