//
//  StudyTimerLiveActivity.swift
//  Organeeza
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import Foundation
import UIKit

@MainActor
enum StudyTimerLiveActivity {
    private typealias TimerActivity = Activity<StudyTimerAttributes>
    private static var requestedActivities: [UUID: TimerActivity] = [:]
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
            let activities = activities(for: themeID)
            if startedAt != nil && accumulated == 0 {
                // Uma nova sessão também limpa cartões deixados por versões anteriores.
                for activity in activities {
                    await activity.end(nil, dismissalPolicy: .immediate)
                }
            } else if let activity = activities.first(where: { $0.activityState == .active || $0.activityState == .stale }) {
                await activity.update(content)
                return
            }

            guard startedAt != nil, ActivityAuthorizationInfo().areActivitiesEnabled else { return }
            do {
                requestedActivities[themeID] = try TimerActivity.request(
                    attributes: StudyTimerAttributes(themeID: themeID),
                    content: content, pushType: nil
                )
            } catch {
                print("Não foi possível iniciar a Live Activity: \(error)")
            }
        }
    }

    static func end(themeID: UUID) {
        // O usuário pode bloquear o iPhone logo após confirmar o reinício.
        let app = UIApplication.shared
        var taskID = UIBackgroundTaskIdentifier.invalid
        let finish: @MainActor () -> Void = {
            guard taskID != .invalid else { return }
            app.endBackgroundTask(taskID)
            taskID = .invalid
        }
        taskID = app.beginBackgroundTask(withName: "Encerrar cronômetro", expirationHandler: finish)
        enqueue {
            defer { finish() }
            for activity in activities(for: themeID) {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
            requestedActivities.removeValue(forKey: themeID)
        }
    }

    /// Recupera encerramentos interrompidos antes da suspensão ou término do app.
    static func removeOrphanedActivities(repository: ThemeRepository) {
        enqueue {
            let activities = TimerActivity.activities
            guard !activities.isEmpty, let themes = try? repository.fetchAll() else { return }
            let inProgress = Set(themes.filter {
                $0.timerStartedAt != nil || ($0.timerAccumulatedTime ?? 0) > 0
            }.map(\.id))
            for activity in activities where !inProgress.contains(activity.attributes.themeID) {
                await activity.end(nil, dismissalPolicy: .immediate)
                requestedActivities.removeValue(forKey: activity.attributes.themeID)
            }
        }
    }

    private static func activities(for themeID: UUID) -> [TimerActivity] {
        var matches = TimerActivity.activities.filter { $0.attributes.themeID == themeID }
        // Inclui a atividade recém-criada mesmo antes de aparecer na lista do sistema.
        if let requested = requestedActivities[themeID], !matches.contains(where: { $0.id == requested.id }) {
            matches.append(requested)
        }
        return matches.filter { $0.activityState != .dismissed }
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
