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
@Test func tabsShareTimerAndExcludePausedTime() throws {
    let theme = try Theme(title: "Cálculo", helpLevel: 3, colorKey: "LightCyan")
    let saveState: (TimeInterval, Date?) throws -> Void = { accumulatedTime, startedAt in
        theme.timerAccumulatedTime = accumulatedTime
        theme.timerStartedAt = startedAt
    }

    let themesTab = TimerViewModel(theme: theme, plannedDuration: 1800, saveTimerState: saveState)
    let rhythmTab = TimerViewModel(theme: theme, plannedDuration: 1800, saveTimerState: saveState)
    let beginning = Date(timeIntervalSince1970: 0)

    try themesTab.start(at: beginning)
    #expect(rhythmTab.isRunning)
    try rhythmTab.start(at: beginning.addingTimeInterval(60))
    #expect(rhythmTab.startedAt == beginning)

    try rhythmTab.pause(at: beginning.addingTimeInterval(10 * 60))
    #expect(!themesTab.isRunning)
    #expect(themesTab.accumulatedTime == 10 * 60)

    try themesTab.start(at: beginning.addingTimeInterval(15 * 60))
    let end = beginning.addingTimeInterval(17 * 60)
    #expect(rhythmTab.elapsedTime(at: end) == 12 * 60)
    #expect(rhythmTab.remainingTime(at: end) == 18 * 60)

    try rhythmTab.reset()
    #expect(!themesTab.isRunning)
    #expect(themesTab.accumulatedTime == 0)
}

@MainActor
@Test func redistributionUpdatesTheRunningDeadlineAndPreservesOvertime() throws {
    let physics = try Theme(title: "Física", helpLevel: 2, colorKey: "LightCyan")
    let other = try Theme(title: "Química", helpLevel: 5, colorKey: "LightGreen")
    let user = try User(name: "Ana", studyDayCount: 1, availableMinutesPerDay: 60)
    let calculator = GenerateStudyPlanUseCase()
    func minutes(for themes: [Theme]) throws -> Int {
        let plan = try #require(calculator.execute(user: user, themes: themes))
        return try #require(plan.themes.first { $0.id == physics.id }).recommendedMinutes
    }

    let start = Date(timeIntervalSince1970: 1_000_000)
    physics.studySessions.append(StudySession(duration: 30 * 60))
    physics.timerStartedAt = start
    let original = try minutes(for: [physics])
    let revised = try minutes(for: [physics, other])
    #expect(revised < 30)
    let originalState = StudyTimerLiveActivity.state(for: physics, recommendedMinutes: original)
    #expect(originalState?.phase == .running(startedAt: start, endsAt: start.addingTimeInterval(30 * 60)))

    let savedBalance = TimeInterval((revised - 30) * 60)
    let newState = StudyTimerLiveActivity.state(for: physics, recommendedMinutes: revised)
    #expect(newState?.phase == .running(startedAt: start, endsAt: start.addingTimeInterval(savedBalance)))
    #expect(StudyTimerLiveActivity.state(for: other, recommendedMinutes: 45) == nil)

    let timer = TimerViewModel(theme: physics, plannedDuration: TimeInterval(revised * 60)) { elapsed, date in
        physics.timerAccumulatedTime = elapsed
        physics.timerStartedAt = date
    }
    let pause = start.addingTimeInterval(10)
    #expect(timer.studyBalance(at: pause) == savedBalance - 10)
    #expect(timer.remainingTime(at: pause) == 0)
    try timer.pause(at: pause)
    let paused = StudyTimerLiveActivity.state(for: physics, recommendedMinutes: revised)
    #expect(paused?.phase == .paused(remainingSeconds: savedBalance - 10))
    #expect(timer.studyBalance(at: pause.addingTimeInterval(60)) == savedBalance - 10)
}

@MainActor
@Test func balanceCrossesZeroWithoutRestarting() throws {
    let theme = try Theme(title: "Física", helpLevel: 3, colorKey: "LightCyan")
    let start = Date(timeIntervalSince1970: 0)
    theme.timerStartedAt = start
    theme.studySessions.append(StudySession(duration: 59))
    let timer = TimerViewModel(theme: theme, plannedDuration: 60) { _, _ in }
    #expect(timer.studyBalance(at: start) == 1)
    #expect(timer.studyBalance(at: start.addingTimeInterval(1)) == 0)
    #expect(timer.studyBalance(at: start.addingTimeInterval(2)) == -1)
    #expect(timer.isRunning)
}
