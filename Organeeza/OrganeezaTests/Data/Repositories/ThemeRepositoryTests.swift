//
//  ThemeRepositoryTests.swift
//  Organeeza
//
//  Created by Pedro Canute on 30/11/26.
//

import Testing
import SwiftData
import Foundation
@testable import Organeeza


@MainActor
struct ThemeRepositoryTests {
    private let container: ModelContainer
    private let repository: ThemeRepository
    
    
    init() throws {
        let schema = Schema([User.self, Theme.self, Exam.self, StudySession.self])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        self.container = container
        self.repository = ThemeRepository(context: ModelContext(container))
        self.themeWithoutExam = try Theme(title: "Calculo", helpLevel: 3, colorKey: "LightGreen")
        
        let p1 = Exam(title: "P1", date: Date())
        self.exam = p1
        self.themeWithExam = try Theme(title: "Fisica", helpLevel: 5, colorKey: "Red", exams: [p1])
        }
    
    let exam: Exam
    let themeWithoutExam: Theme
    let themeWithExam: Theme
    
    @Test func addPersistentTheme() throws {
        
        let readContext = ModelContext(container)
        try repository.add(themeWithoutExam)
        
        let savedThemes = try readContext.fetch(FetchDescriptor<Theme>())
        
        #expect(savedThemes.map(\.title) == ["Calculo"])
        #expect(savedThemes.map(\.exams) == [[]])
    }
    
    @Test func savesStudySessionForTheme() throws {
        let calculus = themeWithoutExam
        try repository.add(calculus)
        try repository.addStudySession(to: calculus, duration: 8 * 60)

        let readContext = ModelContext(container)
        let themes = try readContext.fetch(FetchDescriptor<Theme>())
        let savedCalculus = try #require(themes.first { $0.title == calculus.title })

        #expect(savedCalculus.studySessions.count == 1)
        #expect(savedCalculus.studySessions.first?.duration == 480)
    }
    
    @Test func limitsManualTimePerEntry() throws {
        let theme = themeWithoutExam
        try repository.add(theme)
        try repository.addStudySession(to: theme, duration: 60)
        try repository.addStudySession(to: theme, duration: (23 * 60 + 59) * 60)
        #expect(throws: ThemeRepositoryError.invalidStudyDuration) {
            try repository.addStudySession(to: theme, duration: 24 * 3600)
        }
        try repository.addStudySession(to: theme, duration: 40 * 3600, source: .timer)
        #expect(theme.studySessions.count == 3)
    }

    @Test func manualTimeReducesTheTimerBalanceAcrossReopens() throws {
        let physics = themeWithExam
        let recommendation = 14 * 60 + 40
        try repository.add(physics)
        try repository.addStudySession(to: physics, duration: (2 * 60 + 10) * 60)

        let reader = ModelContext(container)
        let saved = try #require(reader.fetch(FetchDescriptor<Theme>()).first)
        #expect(saved.remainingStudyBudget(recommendedMinutes: recommendation) == (12 * 60 + 30) * 60)

        try repository.saveTimerState(for: physics, accumulatedTime: 90, startedAt: nil)
        try repository.addStudySession(to: physics, duration: 60)
        #expect(physics.timerAccumulatedTime == 90)
        try repository.addStudySession(to: physics, duration: 90, source: .timer)
        #expect(physics.timerAccumulatedTime == 0)
        #expect(physics.remainingStudyBudget(recommendedMinutes: recommendation) == 44_850)

        try repository.addStudySession(to: physics, duration: 13 * 3600)
        #expect(physics.remainingStudyBudget(recommendedMinutes: recommendation) == 0)
        #expect(physics.studySessions.count == 4)
    }

    @Test func savedSessionKeepsOvertimeAcrossReopens() throws {
        let physics = themeWithoutExam
        try repository.add(physics)
        try repository.saveTimerState(for: physics, accumulatedTime: 5 * 3600, startedAt: nil)
        physics.updateTimerGoal(from: 120, to: 60)
        try repository.addStudySession(to: physics, duration: 5 * 3600, source: .timer)

        let reader = ModelContext(container)
        let saved = try #require(reader.fetch(FetchDescriptor<Theme>()).first)
        let timer = TimerViewModel(theme: saved, plannedDuration: 3600) { _, _ in }
        #expect(timer.studyBalance() == -3 * 3600)
        #expect(timer.elapsedTime() == 0)
    }

    @Test func addPersistentThemeWithExam() throws {
        let readContext = ModelContext(container)
        try repository.add(themeWithExam)
        
        let savedTheme = try readContext.fetch(FetchDescriptor<Theme>())
        
        let fisicaTheme = try #require(savedTheme.first { $0.title == "Fisica" })
        #expect(fisicaTheme.exams.contains { prova in prova.title == "P1" })
   
    }
    
    @Test func fetchAllThemes() throws {
        try repository.add(themeWithExam)
        try repository.add(themeWithoutExam)
        let themes = try repository.fetchAll()
        
        #expect(themes.count == 2)
        #expect(themes.map(\.title).first == "Fisica")
        #expect(themes.contains(themeWithExam))
        #expect(themes.contains(themeWithoutExam))
    }
    
    @Test func deleteTheme() throws {
        try repository.add(themeWithExam)
        let themesBefore = try repository.fetchAll()
        
        try #require(themesBefore.contains(themeWithExam))
        
        try repository.delete(theme: themeWithExam)
        
        let themesAfter = try repository.fetchAll()
        #expect(themesAfter.isEmpty)
    }
    
    @Test func removeExamFromTheme() throws {
        let p2 = Exam(title: "P2", date: Date())
        let theme = try Theme(title: "Estatistica", helpLevel: 2, colorKey: "red", exams: [p2])
        try repository.add(theme)
        #expect(theme.hasExam == true)
        
        try repository.removeExam(p2, from: theme)
        
        #expect(theme.hasExam == false)
    }
}
