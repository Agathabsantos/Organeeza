//
//  Exam.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData
import Foundation

@Model
final class Exam {
    var title: String
    var date: Date
    
    init(title: String, date: Date) {
        self.title = title
        self.date = date
    }
}
