//
//  OnboardingViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 03/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class OnboardingViewModel {
    private let repository: UserRepository
    
    var name: String = ""
    var days = ""
    var hours: Int = 0
    var minutes: Int = 0
    
    /// Quantidade de dias convertida para número.
    var studyDayCount: Int {
        Int(days) ?? 0
    }
    
    /// Tempo por dia convertido para minutos.
    var availableMinutesPerDay: Int {
        hours * 60 + minutes
    }
    
    /// O botão "Começar" só funciona com tudo preenchido.
    var canStart: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
        && studyDayCount > 0
        && availableMinutesPerDay > 0
    }
    
    init(repository: UserRepository) {
        self.repository = repository
        
    }
    
    func save() throws {
        try repository.create(name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay)
        
    }
   
}
