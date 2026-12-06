//
//  TimerViewModelTests.swift
//  Organeeza
//
//  Created by Pedro Canute on 06/12/26.
//

import Testing
import Foundation
@testable import Organeeza

@MainActor
@Test func pauseDoesNotCountAsStudyTime() {
    let timer = TimerViewModel(plannedDuration: 30 * 60)
    let beginning = Date(timeIntervalSince1970: 0)
    
    timer.start(at: beginning)
    timer.pause(at: beginning.addingTimeInterval(10 * 60))
    timer.start(at: beginning.addingTimeInterval(15 * 60))
    
    let elapsed = timer.elapsedTime(at: beginning.addingTimeInterval(17 * 60))
    #expect(elapsed == 12 * 60)
    
    let remaining = timer.remainingTime(at: beginning.addingTimeInterval(17 * 60))
    #expect(remaining == 18 * 60)
}
