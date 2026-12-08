//
//  GenerateStudyPlanUseCase.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 06/12/26.
//

import Foundation

struct GenerateStudyPlanUseCase {

    private let calculator: StudyCalculator

    init(calculator: StudyCalculator = StudyCalculator()) {
        self.calculator = calculator
    }

    func execute(user: User, themes: [Theme], referenceDate: Date = .now, calendar: Calendar = .current) -> StudyPlanFeedback? {

        let inputs = themes.map { theme in
            ThemePlanningInput(
                id: theme.id,
                title: theme.title,
                helpLevel: theme.helpLevel,
                isManuallyPrioritized: theme.isPriority,
                examDates: theme.exams.map(\.date)
            )
        }

        return calculator.generateStudyPlan(
            themes: inputs,
            studyDayCount: user.studyDayCount,
            availableMinutesPerDay: user.availableMinutesPerDay,
            referenceDate: referenceDate,
            calendar: calendar
        )
    }
}
