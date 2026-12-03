//
//  OnboardingViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 03/12/26.
//

import Foundation
import Observation

@MainActor
final class OnboardingViewModel {
    private let repository: UserRepository
    
    var name: String = ""
    var studyDayCount: Int = 1
    var availableMinutesPerDay: Int = 0
    
    init(repository: UserRepository) {
        self.repository = repository
        
    }
    
    func save() throws {
        try repository.create(name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay)
        
    }
   
}
