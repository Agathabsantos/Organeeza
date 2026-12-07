//
//  DistributionRules.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 03/12/26.
//

import SwiftUI

struct DistributionRules {
    
    let priorityUser: Double = 1.25
   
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
    
    /// Retorna o bônus de prioridade manual conforme a escolha do usuário.
    ///
    /// - Parameter isPrioritized: Indica se o usuário deseja priorizar o tema.
    /// - Returns: O valor de `priorityUser` quando a prioridade está ativada. Se não estiver, retorna 0.
    func manualPriorityBonus(isPrioritized: Bool) -> Double {
           return isPrioritized ? priorityUser : 0.00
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
