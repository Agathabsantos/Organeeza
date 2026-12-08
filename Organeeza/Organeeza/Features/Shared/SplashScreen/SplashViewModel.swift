//
//  SplashViewModel.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 08/12/26.
//

import SwiftUI
import Observation

@Observable

class SplashViewModel {
    
    var showHexagons = false
    
    // posição dos hexágonos
     let hexagons: [HexagonModel] = [
        HexagonModel(x: 0.18, y: 0.18, size: 105, opacity: 1, rotation: -12, delay: 0.0),
        HexagonModel(x: 0.72, y: 0.12, size: 175, opacity: 1, rotation: 15, delay: 0.15),
        HexagonModel(x: 0.50, y: 0.35, size: 85, opacity: 1, rotation: -20, delay: 0.3),
        HexagonModel(x: 0.32, y: 0.62, size: 135, opacity: 1, rotation: 10, delay: 0.1),
        HexagonModel(x: 0.88, y: 0.53, size: 95, opacity: 0.55, rotation: -15, delay: 0.4),
        HexagonModel(x: 0.12, y: 0.83, size: 75, opacity: 0.40, rotation: 18, delay: 0.5),
        HexagonModel(x: 0.75, y: 0.85, size: 150, opacity: 0.65, rotation: -8, delay: 0.25),
        HexagonModel(x: 0.35, y: 0.97, size: 95, opacity: 0.65, rotation: 30, delay: 0.47),
        HexagonModel(x: 0.10, y: 0.40, size: 100, opacity: 0.65, rotation: 30, delay: 0.2),
        HexagonModel(x: 0.90, y: 0.35, size: 130, opacity: 0.65, rotation: 30, delay: 0.35),
        HexagonModel(x: 0.70, y: 0.67, size: 80, opacity: 0.65, rotation: -40, delay: 0.25)
    ]
    
    func startAnimation() {
           showHexagons = true
       }
    
}
