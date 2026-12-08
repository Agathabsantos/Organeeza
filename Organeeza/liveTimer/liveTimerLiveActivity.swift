//
//  liveTimerLiveActivity.swift
//  liveTimer
//
//  Created by Pedro Canute on 08/12/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

private struct TimerReadout: View {
    let phase: StudyTimerAttributes.Phase

    var body: some View {
        switch phase {
        case let .running(startedAt, endsAt):
            Text(timerInterval: startedAt...endsAt, countsDown: true)
                .monospacedDigit()

        case let .paused(remainingSeconds):
            Text(Duration.seconds(remainingSeconds).formatted(.time(pattern: .minuteSecond)))
                .monospacedDigit()
        }
    }
}

struct liveTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: StudyTimerAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text(context.state.themeTitle)
                TimerReadout(phase: context.state.phase)
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "timer")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TimerReadout(phase: context.state.phase)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.themeTitle)
                }
            } compactLeading: {
                Image(systemName: "timer")
            } compactTrailing: {
                TimerReadout(phase: context.state.phase)
            } minimal: {
                Image(systemName: "timer")
            }
            .keylineTint(Color.red)
        }
    }
}

#Preview(
    "Cronômetro de estudo",
    as: .dynamicIsland(.compact),
    using: StudyTimerAttributes(themeID: UUID())
) {
    liveTimerLiveActivity()
} contentStates: {
    StudyTimerAttributes.ContentState(
        themeTitle: "Cálculo",
        phase: .running(
            startedAt: .now,
            endsAt: .now.addingTimeInterval(18 * 60)
        )
    )

    StudyTimerAttributes.ContentState(
        themeTitle: "Cálculo",
        phase: .paused(remainingSeconds: 5 * 60)
    )
}
