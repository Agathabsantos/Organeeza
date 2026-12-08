//
//  StudyTimeFormatterTests.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 06/12/26.
//

import Testing
import Foundation
@testable import Organeeza

struct StudyTimeFormatterTests {
    
    @Test func formatsMinutes() {
        #expect(StudyTimeFormatter.format(15) == "15min")
        #expect(StudyTimeFormatter.format(45) == "45min")
    }
    
    @Test func formatsWholeHours() {
        #expect(StudyTimeFormatter.format(60) == "1h")
        #expect(StudyTimeFormatter.format(120) == "2h")
    }
    
    @Test func formatsHoursAndRemainingMinutes() {
        #expect(StudyTimeFormatter.format(90) == "1h30min")
        #expect(StudyTimeFormatter.format(150) == "2h30min")
        #expect(StudyTimeFormatter.format(225) == "3h45min")
    }
    
    @Test func rejectsNegativeTime() {
        #expect(StudyTimeFormatter.format(-10) == "Tempo inválido")
    }
    
}
