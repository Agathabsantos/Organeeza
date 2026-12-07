//
//  StudyCalculatorTests.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 05/12/26.
//

import Testing
import Foundation
@testable import Organeeza

struct StudyCalculatorTests {

    private let calculator = StudyCalculator()

    // Fixando calendario pra evitar diferenças de fuso horário.
    private var testCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    // datas fixas de dezembro de 2026.
    private func makeDate(day: Int) -> Date {

        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = day

        return testCalendar.date(from: components)!
    }

    @Test func findNearestExam() {

        let today = makeDate(day: 1)
        let exam1 = makeDate(day: 10)
        let exam2 = makeDate(day: 4)
        let exam3 = makeDate(day: 15)

        let result = calculator.getNextDay(
            examDates: [exam1, exam2, exam3],
            todaysDate: today,
            calendar: testCalendar
        )

        #expect(result == exam2)
    }

    @Test func returnsNilWhenThereAreNoExams() {

        let result = calculator.getNextDay(
            examDates: [],
            todaysDate: makeDate(day: 1),
            calendar: testCalendar
        )

        #expect(result == nil)
    }

    @Test func calculatesDaysUntilExam() {

        let result = calculator.quantityDays(
            todaysDate: makeDate(day: 1),
            nextDay: makeDate(day: 8),
            calendar: testCalendar
        )

        #expect(result == 7)
    }

    @Test func returnsZeroWhenExamIsToday() {

        let result = calculator.quantityDays(
            todaysDate: makeDate(day: 5),
            nextDay: makeDate(day: 5),
            calendar: testCalendar
        )

        #expect(result == 0)
    }

    @Test func calculatesUrgencyForExamInThreeDays() {

        let result = calculator.calculateUrgency(
            examDates: [makeDate(day: 4)],
            todaysDate: makeDate(day: 1),
            calendar: testCalendar
        )

        #expect(result == 1.00)
    }

    @Test func calculatesUrgencyForExamInSevenDays() {

        let result = calculator.calculateUrgency(
            examDates: [makeDate(day: 8)],
            todaysDate: makeDate(day: 1),
            calendar: testCalendar
        )

        #expect(result == 0.50)
    }

    @Test func calculatesUrgencyForExamInFourteenDays() {

        let result = calculator.calculateUrgency(
            examDates: [makeDate(day: 15)],
            todaysDate: makeDate(day: 1),
            calendar: testCalendar
        )

        #expect(result == 0.25)
    }

    @Test func returnsZeroUrgencyWhenThereAreNoExams() {

        let result = calculator.calculateUrgency(
            examDates: [],
            todaysDate: makeDate(day: 1),
            calendar: testCalendar
        )

        #expect(result == 0.00)
    }


    @Test func calculatesCorrectPriorityScore() throws {

        let result = try #require(
            calculator.calculatePriority(
                helpLevel: 3,
                examDates: [makeDate(day: 5)],
                isManuallyPrioritized: true,
                todaysDate: makeDate(day: 1),
                calendar: testCalendar
            )
        )

        // Dificuldade: 1.50
        // Urgência (4 dias): 0.50
        // Prioridade manual: 1.25
        // Total: 3.25

        #expect(result == 3.25)
    }

    @Test func returnsNilForInvalidDifficulty() {

        let result = calculator.calculatePriority(
            helpLevel: 6,
            examDates: [],
            isManuallyPrioritized: false,
            todaysDate: makeDate(day: 1),
            calendar: testCalendar
        )

        #expect(result == nil)
    }

    @Test func calculatesTotalAvailableMinutes() {

        let result = calculator.calculateTotalAvailableMinutes(
            studyDayCount: 2,
            availableMinutesPerDay: 240
        )

        #expect(result == 480)
    }


    @Test func distributesMinutesProportionally() throws {

        let result = try #require(
            calculator.distributeMinutes(
                totalAvailableMinutes: 480,
                helpLevels: [5, 3, 1]
            )
        )

        #expect(result == [213, 160, 107])
    }

    @Test func distributedMinutesEqualAvailableMinutes() throws {

        let result = try #require(
            calculator.distributeMinutes(
                totalAvailableMinutes: 480,
                helpLevels: [5, 3, 1]
            )
        )

        let totalDistributed = result.reduce(0, +)

        #expect(totalDistributed == 480)
    }

    @Test func rejectsInvalidDifficultyDuringDistribution() {

        let result = calculator.distributeMinutes(
            totalAvailableMinutes: 480,
            helpLevels: [5, 6, 1]
        )

        #expect(result == nil)
    }

    @Test func rejectsZeroAvailableMinutes() {

        let result = calculator.distributeMinutes(
            totalAvailableMinutes: 0,
            helpLevels: [5, 3, 1]
        )

        #expect(result == nil)
    }

    @Test func returnsEmptyArrayWhenThereAreNoThemes() {

        let result = calculator.distributeMinutes(
            totalAvailableMinutes: 480,
            helpLevels: []
        )

        #expect(result == [])
    }
}
