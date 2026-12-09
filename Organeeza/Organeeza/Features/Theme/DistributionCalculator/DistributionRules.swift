//
//  DistributionRules.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 03/12/26.
//

import SwiftUI

/// Reúne os pesos de dificuldade e os bônus de urgência e prioridade manual usados na pontuação.
///
/// A calculadora consulta uma instância de `DistributionRules()`. Ao ajustar uma regra, verifique o
/// efeito na classificação e na distribuição de minutos, que usa os pesos de dificuldade.
struct DistributionRules {
    
    private let manualPriorityRate = 0.25
   
    let difficultyLevel: [Int: Double ] = [
        1: 1.00,
        2: 1.25,
        3: 1.50,
        4: 1.75,
        5: 2.00
    ]
    
    /// Obtém o peso correspondente ao nível de dificuldade informado.
    ///
    /// - Parameter level: Nível de dificuldade do tema, de 1 a 5.
    /// - Returns: Peso correspondente ou `nil` caso o nível não esteja
    ///   cadastrado.
    func difficultyWeight(for level: Int) -> Double? {
            return difficultyLevel[level]
        }
    
    /// Retorna 25% da pontuação de dificuldade e urgência quando o tema é prioritário.
    func manualPriorityBonus(for baseScore: Double, isPrioritized: Bool) -> Double {
        isPrioritized ? baseScore * manualPriorityRate : 0
    }

    /// Determina o bônus de urgência de acordo com a distância
    /// em dias até a próxima avaliação.
    ///
    /// São considerados os seguintes intervalos:
    /// - De 0 a 3 dias: 1.00.
    /// - De 4 a 7 dias: 0.50.
    /// - De 8 a 14 dias: 0.25.
    /// - A partir de 15 dias: 0.00.
    ///
    /// - Parameter daysUntil: Quantidade de dias até a avaliação.
    ///   Pode ser `nil` quando não existe uma avaliação cadastrada.
    /// - Returns: Bônus correspondente ao intervalo.
  
    func bonusUrgency(for daysUntil: Int?) -> Double {
        guard let daysUntil else{
            return 0.0
        }
        
        switch daysUntil{
        case ..<4:
            return 1.00
        case 4...7:
            return 0.50
        case 8...14:
            return 0.25
        default:
            return 0.0
   
        }
    }
}
