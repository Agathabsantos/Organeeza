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
