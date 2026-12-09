//
//  HexagonModel.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 08/12/26.
//

import SwiftUI

/// Descreve a posição, o tamanho e a animação de um hexágono da abertura.
///
/// Em `SplashViewModel.hexagons`, use coordenadas proporcionais entre 0 e 1 para posicionar a imagem. O
/// atraso individual permite que os hexágonos apareçam em sequência.
struct HexagonModel: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
    let rotation: Double
    let delay: Double
}
