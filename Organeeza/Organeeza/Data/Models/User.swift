//
//  User.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData

@Model
final class User {
    var name: String
    var studyDayCount: Int
    var availableMinutesPerDay: Int
    
    init(name: String, studyDayCount: Int, availableMinutesPerDay: Int) {
        self.name = name
        self.studyDayCount = studyDayCount
        self.availableMinutesPerDay = availableMinutesPerDay
    }
}
