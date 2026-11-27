//
//  Objective.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData

@Model
final class Objective {
    var title: String
    var helpLevel: Int
    var colorKey: String
    
    @Relationship(deleteRule: .cascade)
    var exams: [Exam] = []
    
    var hasExam: Bool {
        return !exams.isEmpty
    }
    
    init(title: String, helpLevel: Int, colorKey: String, exams: [Exam] = []) {
        self.title = title
        self.helpLevel = helpLevel
        self.colorKey = colorKey
        self.exams = exams
    }
    
}
