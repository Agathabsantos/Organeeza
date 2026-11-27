//
//  Objective.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData

/// Uma matéria ou tarefa para a qual o estudante deseja se preparar.
///
/// O estudante pode cadastrar um objetivo sem avaliações e adicionar
/// instâncias de ``Exam`` conforme as datas forem definidas.
@Model
final class Objective {
    var title: String
    var helpLevel: Int
    var colorKey: String
    
    /// A lista de avaliações vinculadas ao objetivo.
    ///
    /// Excluir o objetivo também exclui essas avaliações.
    @Relationship(deleteRule: .cascade)
    var exams: [Exam] = []
    
    /// Uma propriedade calculada que retorna se o ``Objective`` possui ou não uma avaliação, verificando se a lista de avaliações não esta vazia
    var hasExam: Bool {
        return !exams.isEmpty
    }
    
    /// Cria um Objetivo com título, nível de ajuda necessária, código da cor escolhida e a lista de avaliações.
    ///
    ///  - Parameters:
    ///  - title: Título do objetivo escolhido pelo estudante
    ///  - helpLevel: Nível de ajuda que o estudante precisa num objetivo de 1 a 5.
    ///  > Important: O nível de ajuda aceita qualquer valor inteiro, mas a regra impõe que seu valor deve ser entre 1 e 5.
    ///  - colorKey: Nome da cor escolhida pelo usuário para o objetivo
    ///  - exams: Lista de avaliações, caso o usuário não tenha avaliações a lista fica vazia. []
    init(title: String, helpLevel: Int, colorKey: String, exams: [Exam] = []) {
        self.title = title
        self.helpLevel = helpLevel
        self.colorKey = colorKey
        self.exams = exams
    }
    
}
