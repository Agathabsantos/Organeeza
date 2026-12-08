//
//  TipsButton.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 07/12/26.
//

import SwiftUI

/// Botão circular "?" que abre o ``TipsPopover`` com as dicas de uma tela.
///
/// O popover abre sempre abaixo do botão, com a setinha para cima.
/// A setinha sai do canto esquerdo do botão: como ele costuma ficar
/// colado na borda da tela, isso afasta a setinha do canto do card,
/// que continua arredondado.
///
/// ```swift
/// TipsButton(tips: ScreenTip.rhythmTips)
/// ```
struct TipsButton: View {
    /// Dicas exibidas no popover.
    let tips: [ScreenTip]

    /// Controla se o popover está aberto.
    @State private var isShowingTips = false

    var body: some View {
        Button("Dicas", systemImage: "questionmark.circle") {
            isShowingTips = true
        }
        .labelStyle(.iconOnly)
        .font(.system(size: 20))
        .foregroundStyle(Color("LabelColor"))
        .frame(width: 44, height: 44)
        .glassEffect(.regular.interactive(), in: .circle)
        .popover(isPresented: $isShowingTips, attachmentAnchor: .point(.bottomLeading), arrowEdge: .top) {
            TipsPopover(tips: tips)
        }
    }
}

#Preview {
    TipsButton(tips: ScreenTip.themeTips)
}
