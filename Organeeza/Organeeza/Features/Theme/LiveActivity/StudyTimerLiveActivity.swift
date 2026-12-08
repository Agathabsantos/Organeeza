//
//  StudyTimerLiveActivity.swift
//  Organeeza
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import Foundation

enum StudyTimerLiveActivity {
    @MainActor
    static func start(theme: Theme, startedAt: Date, remainingTime: TimeInterval) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }

        let existingActivity = Activity<StudyTimerAttributes>.activities.first {
            $0.attributes.themeID == theme.id
        }
        guard existingActivity == nil else { return }

        let endsAt = startedAt.addingTimeInterval(max(0, remainingTime))
        let state = StudyTimerAttributes.ContentState(
            themeTitle: theme.title,
            phase: .running(startedAt: startedAt, endsAt: endsAt)
        )

        do {
            _ = try Activity<StudyTimerAttributes>.request(
                attributes: StudyTimerAttributes(themeID: theme.id),
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            print("Não foi possível iniciar a Live Activity: \(error)")
        }
    }
}
