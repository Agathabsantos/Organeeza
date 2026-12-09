//
//  StudyTimerLiveActivity.swift
//  Organeeza
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import Foundation
import UIKit

/// Gerencia pelo ActivityKit a atividade do cronômetro de cada tema na tela bloqueada e na Dynamic
/// Island.
///
/// Ao reagir a mudanças do cronômetro, `AppTabView` obtém o estado com `state(for:recommendedMinutes:)`
/// e o envia a `sync(themeID:state:canStart:)`. Para encerrar a atividade de um tema, use
/// `end(themeID:)`.
@MainActor
enum StudyTimerLiveActivity {
    private typealias TimerActivity = Activity<StudyTimerAttributes>
    private static var requestedActivities: [UUID: TimerActivity] = [:]
    private static var lastChange: Task<Void, Never>?

    /// Usa a mesma meta do cronômetro do tema para manter o excedente após uma redistribuição.
    static func state(for theme: Theme, recommendedMinutes: Int) -> StudyTimerAttributes.ContentState? {
        let accumulated = theme.timerAccumulatedTime ?? 0
        guard theme.timerStartedAt != nil || accumulated > 0 else { return nil }

        let goal = theme.timerGoalDuration ?? TimeInterval(recommendedMinutes) * 60
        let balance = goal - theme.recordedStudyTime - accumulated
        let phase: StudyTimerAttributes.Phase
        if let start = theme.timerStartedAt {
            phase = .running(startedAt: start, endsAt: start.addingTimeInterval(balance))
        } else {
            phase = .paused(remainingSeconds: balance)
        }
        return .init(themeTitle: theme.title, colorKey: theme.colorKey, phase: phase)
    }

    static func sync(themeID: UUID, state: StudyTimerAttributes.ContentState, canStart: Bool) {
        let staleDate = state.phase.overtimeDate.flatMap { $0 > .now ? $0 : nil }
        let content = ActivityContent(state: state, staleDate: staleDate)
        enqueue {
            let active = activities(for: themeID).filter { $0.activityState == .active || $0.activityState == .stale }
            if let activity = active.first {
                await activity.update(content)
                for duplicate in active.dropFirst() {
                    await duplicate.end(nil, dismissalPolicy: .immediate)
                }
                return
            }

            guard canStart, ActivityAuthorizationInfo().areActivitiesEnabled else { return }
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
