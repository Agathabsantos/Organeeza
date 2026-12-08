//
//  StudyTimerLiveActivity.swift
//  Organeeza
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import Foundation

@MainActor
enum StudyTimerLiveActivity {
    private typealias TimerActivity = Activity<StudyTimerAttributes>
    private static var lastChange: Task<Void, Never>?

    static func sync(theme: Theme, recommendedMinutes: Int) {
        let accumulated = theme.timerAccumulatedTime ?? 0
        let startedAt = theme.timerStartedAt
        guard startedAt != nil || accumulated > 0 else {
            end(themeID: theme.id)
            return
        }

        let themeID = theme.id
        let remaining = max(0, theme.remainingStudyBudget(recommendedMinutes: recommendedMinutes) - accumulated)
        let phase: StudyTimerAttributes.Phase
        if let startedAt {
            phase = .running(startedAt: startedAt, endsAt: startedAt.addingTimeInterval(remaining))
        } else {
            phase = .paused(remainingSeconds: remaining)
        }
        let state = StudyTimerAttributes.ContentState(
            themeTitle: theme.title, colorKey: theme.colorKey, phase: phase
        )
        let content = ActivityContent(state: state, staleDate: nil)

        enqueue {
            let activities = ongoingActivities(for: themeID)
            if startedAt != nil && accumulated == 0 {
                // Uma nova sessão também limpa cartões deixados por versões anteriores.
                for activity in activities {
                    await activity.end(nil, dismissalPolicy: .immediate)
                }
            } else if let activity = activities.first {
                await activity.update(content)
                return
            }

            guard startedAt != nil, ActivityAuthorizationInfo().areActivitiesEnabled else { return }
            do {
                _ = try TimerActivity.request(
                    attributes: StudyTimerAttributes(themeID: themeID),
                    content: content, pushType: nil
                )
            } catch {
                print("Não foi possível iniciar a Live Activity: \(error)")
            }
        }
    }

    static func end(themeID: UUID) {
        enqueue {
            for activity in ongoingActivities(for: themeID) {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    private static func ongoingActivities(for themeID: UUID) -> [TimerActivity] {
        TimerActivity.activities.filter {
            $0.attributes.themeID == themeID && ($0.activityState == .active || $0.activityState == .stale)
        }
    }

    /// Mantém a ordem dos toques mesmo quando o ActivityKit suspende uma atualização.
    private static func enqueue(_ change: @escaping @MainActor () async -> Void) {
        let previous = lastChange
        lastChange = Task {
            await previous?.value
            await change()
        }
    }
}
