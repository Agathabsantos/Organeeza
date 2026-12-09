//
//  SplashViewModel.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 08/12/26.
//

import SwiftUI
import Observation

@Observable

/// Fornece os hexágonos da animação de abertura e o estado que controla sua entrada.
///
/// A `SplashView` mantém uma instância em `@State`, percorre `hexagons` e ativa `showHexagons` quando
/// aparece.
class SplashViewModel {
    
    var showHexagons = false
    
    // posição dos hexágonos
     let hexagons: [HexagonModel] = [
        HexagonModel(x: 0.24, y: 0.50, size: 80, opacity: 1, rotation: 20, delay: 0.0),
        HexagonModel(x: 0.58, y: 0.51, size: 80, opacity: 1, rotation: 20, delay: 0.3),
        HexagonModel(x: 0.58, y: 0.60, size: 80, opacity: 1, rotation: 20, delay: 0.4),
        
        HexagonModel(x: 0.41, y: 0.46, size: 80, opacity: 0.70, rotation: 20, delay: 0.1),
        HexagonModel(x: 0.41, y: 0.55, size: 80, opacity: 0.70, rotation: 20, delay: 0.2),
        HexagonModel(x: 0.75, y: 0.56, size: 80, opacity: 0.70, rotation: 20, delay: 0.5)
    ]
    
    func startAnimation() {
           showHexagons = true
       }
    
}
