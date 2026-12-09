//
//  Hexagon.swift
//  Organeeza
//

import SwiftUI

/// Forma de hexágono (favo de mel), usada como decoração nos cards.
///
/// No fundo do card de resumo, use `Hexagon().fill(Color("MyRhythmVCardHoneyCombCellColor"))` e defina o
/// tamanho com `frame`.
struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        var path = Path()
        path.move(to: CGPoint(x: w * 0.25, y: 0))
        path.addLine(to: CGPoint(x: w * 0.75, y: 0))
        path.addLine(to: CGPoint(x: w, y: h * 0.5))
        path.addLine(to: CGPoint(x: w * 0.75, y: h))
        path.addLine(to: CGPoint(x: w * 0.25, y: h))
        path.addLine(to: CGPoint(x: 0, y: h * 0.5))
        path.closeSubpath()
        return path
    }
}

#Preview {
    Hexagon()
        .fill(Color("MyRhythmVCardHoneyCombCellColor"))
        .frame(width: 120, height: 104)
}
