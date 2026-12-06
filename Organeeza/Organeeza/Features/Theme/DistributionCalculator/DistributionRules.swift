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
    
    func difficultyWeight(for level: Int) -> Double? {
            return difficultyLevel[level]
        }
    
    func manualPriorityBonus(isPrioritized: Bool) -> Double {
           return isPrioritized ? priorityUser : 0.00
       }
    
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
