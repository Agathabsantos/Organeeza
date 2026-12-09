//
//  liveTimerBundle.swift
//  liveTimer
//
//  Created by Pedro Canute on 08/12/26.
//

import WidgetKit
import SwiftUI

/// Ponto de entrada da extensão WidgetKit.
///
/// O sistema carrega o bundle por `@main`. Inclua em `body` os widgets e as Live Activities que a
/// extensão oferece.
@main
struct liveTimerBundle: WidgetBundle {
    var body: some Widget {
        liveTimer()
        liveTimerLiveActivity()
    }
}
