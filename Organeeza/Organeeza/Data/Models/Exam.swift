//
//  Exam.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData
import Foundation

/// Uma avaliação prevista para um tema de estudo.
///
/// Um ``Theme`` pode reunir várias avaliações, como a P1 e a P2
/// de Matemática Discreta.
///
/// No formulário, crie `Exam(title: "P1", date: examDate)` e associe a avaliação ao tema. O planejamento
/// consulta essas datas para determinar a urgência.
@Model
final class Exam {
    var title: String
    var date: Date
    
    /// Cria uma avaliação com o nome e a data informados.
    ///
    /// - Parameters:
    ///   - title: O nome escolhido pelo estudante.
    ///   - date: A data em que a avaliação está prevista para ocorrer.
    init(title: String, date: Date) {
        self.title = title
        self.date = date
    }
}
