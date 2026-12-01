//
//  ThemeTests.swift
//  Organeeza
//
//  Created by Pedro Canute on 30/11/26.
//

import Testing
import Foundation
@testable import Organeeza

@MainActor
struct ThemeTests {
    @Test func newTheme() {
        let theme = Theme(title: "Key", helpLevel: 1, colorKey: "red")
        
        #expect(theme.title == "Key")
        #expect(theme.helpLevel == 1)
        #expect(theme.colorKey == "red")
    }
    
    @Test func newThemeWithoutExams() {
        let theme = Theme(title: "Cálculo", helpLevel: 3, colorKey: "blue")

        #expect(theme.exams.isEmpty)
        #expect(theme.hasExam == false)
    }
    
    @Test func newThemeWithOneExam() {
        let p1 = Exam(title: "P1", date: Date())
        let theme = Theme(title: "Fisica", helpLevel: 4, colorKey: "green", exams: [p1])
        
        #expect(theme.exams.count == 1)
        #expect(theme.exams.contains(p1))
        #expect(theme.hasExam == true)
    }
    @Test func newThemeWithMoreThanOneExam() {
        let p1 = Exam(title: "P1", date: Date())
        let p2 = Exam(title: "P2", date: Date())
        let p3 = Exam(title: "P2", date: Date())
        let theme = Theme(title: "Fisica", helpLevel: 4, colorKey: "green", exams: [p1, p2, p3])
        
        #expect(theme.exams.count == 3)
        #expect(theme.exams.contains(p1))
        #expect(theme.exams.contains(p2))
        #expect(theme.exams.contains(p3))
        #expect(theme.hasExam == true)
    }
    
    @Test func newThemeWithExamAndFurtherExamRemoval() {
        let p1 = Exam(title: "P1", date: Date())
        let theme = Theme(title: "Quimica", helpLevel: 5, colorKey: "red", exams: [p1])
        theme.exams.remove(at: 0)
        
        #expect(!(theme.exams.contains(p1)))
        #expect(theme.hasExam == false)
    }
}

