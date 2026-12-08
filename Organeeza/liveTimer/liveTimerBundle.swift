//
//  liveTimerBundle.swift
//  liveTimer
//
//  Created by Pedro Canute on 08/12/26.
//

import WidgetKit
import SwiftUI

@main
struct liveTimerBundle: WidgetBundle {
    var body: some Widget {
        liveTimer()
        liveTimerLiveActivity()
    }
}
