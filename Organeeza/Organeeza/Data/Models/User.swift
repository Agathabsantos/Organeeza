//
//  User.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData

/// Representa o estudante e sua disponibilidade para estudar.
@Model
final class User {
    var name: String
    var studyDayCount: Int
    var availableMinutesPerDay: Int
    
    
    /// Cria o perfil do estudante.
    ///
    /// - Parameters:
    ///   - name: O nome do estudante.
    ///   - studyDayCount: A quantidade de dias em que pretende estudar.
    ///   - availableMinutesPerDay: O tempo disponível em cada dia, em minutos,
    ///     para dividir entre todos os objetivos de estudo.
    init(name: String, studyDayCount: Int, availableMinutesPerDay: Int) {
        self.name = name
        self.studyDayCount = studyDayCount
        self.availableMinutesPerDay = availableMinutesPerDay
    }
}
