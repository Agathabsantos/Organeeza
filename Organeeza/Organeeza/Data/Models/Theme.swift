//
//  Theme.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData
import Foundation

enum ThemeError: LocalizedError {
    case invalidTitle
    case titleTooLong
    case invalidHelpLevel

    var errorDescription: String? {
        switch self {
        case .invalidTitle: "Informe o nome do tema."
        case .titleTooLong: "Use até \(Theme.maxTitleLength) caracteres no nome do tema."
        case .invalidHelpLevel: "Escolha uma dificuldade de 1 a 5."
        }
    }
}

/// Uma matéria ou tarefa para a qual o estudante deseja se preparar.
///
/// O estudante pode cadastrar um tema sem avaliações e adicionar
/// instâncias de ``Exam`` conforme as datas forem definidas.
@Model
final class Theme {
    nonisolated static let maxTitleLength = 60

    var id: UUID
    var title: String
    var helpLevel: Int
    var colorKey: String
    var isPriority: Bool
    
    // MARK: - Estado do cronômetro
    /// Tempo acumulado antes das pausas, em segundos.
    var timerAccumulatedTime: TimeInterval? = 0

    /// Data e horário em que o trecho atual começou. Se for nil, o cronômetro está pausado.
    var timerStartedAt: Date?

    /// Saldo gravado pelas versões anteriores do cronômetro.
    var timerPlannedDuration: TimeInterval?
    
    /// A lista de avaliações vinculadas ao tema.
    ///
    /// Excluir o tema também exclui essas avaliações.
    @Relationship(deleteRule: .cascade)
    var exams: [Exam] = []
    
    @Relationship(deleteRule: .cascade)
    var studySessions: [StudySession] = []
    
    var recordedStudyTime: TimeInterval {
        studySessions.reduce(0) { $0 + $1.duration }
    }

    /// Saldo da recomendação em segundos, antes de descontar o trecho ainda em andamento.
    func remainingStudyBudget(recommendedMinutes: Int) -> TimeInterval {
        max(0, TimeInterval(recommendedMinutes) * 60 - recordedStudyTime)
    }

    /// Uma propriedade calculada que retorna se o ``Theme`` possui ou não uma avaliação, verificando se a lista de avaliações não esta vazia
    var hasExam: Bool {
        return !exams.isEmpty
    }
    
    /// Cria um Tema com título, nível de ajuda necessária, código da cor escolhida e a lista de avaliações.
    ///
    ///  - Parameters:
    ///  - title: Título do tema escolhido pelo estudante
    ///  - helpLevel: Nível de ajuda que o estudante precisa num tema de 1 a 5.
    ///  > Important: O nível de ajuda aceita qualquer valor inteiro, mas a regra impõe que seu valor deve ser entre 1 e 5.
    ///  - colorKey: Nome da cor escolhida pelo usuário para o tema
    ///  - exams: Lista de avaliações, caso o usuário não tenha avaliações a lista fica vazia. []
    init(id: UUID = UUID(), title: String, helpLevel: Int, colorKey: String, exams: [Exam] = [], isPriority: Bool = false) throws {
        self.id = id
        self.title = try Self.validate(title: title, helpLevel: helpLevel)
        self.helpLevel = helpLevel
        self.colorKey = colorKey
        self.exams = exams
        self.isPriority = isPriority
    }

    /// Valida o título e o nível de ajuda e devolve o título sem espaços ou quebras de linha nas pontas.
    ///
    /// - Parameter existingTitle: Nome já salvo. Se coincidir com o título normalizado, a edição preserva um nome antigo acima de ``maxTitleLength``. Títulos novos ou renomeados seguem o limite atual.
    static func validate(title: String, helpLevel: Int, existingTitle: String? = nil) throws -> String {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else {
            throw ThemeError.invalidTitle
        }
        guard trimmedTitle.count <= maxTitleLength || trimmedTitle == existingTitle else {
            throw ThemeError.titleTooLong
        }
        
        guard (1...5).contains(helpLevel) else {
            throw ThemeError.invalidHelpLevel
        }
        return trimmedTitle
    }
}
