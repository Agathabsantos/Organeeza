//
//  ThemeRepository.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData
import Foundation

enum StudySessionSource {
    case manual
    case timer
}

enum ThemeRepositoryError: Error {
    case examNotFound
    case invalidStudyDuration
}

/// Persiste temas e suas avaliações no SwiftData.
///
/// Ao editar um tema, as avaliações que saem da relação são excluídas na mesma transação.
/// Ao excluir o tema inteiro, o SwiftData remove suas avaliações pela regra de cascata.
///
/// ```swift
/// let repository = ThemeRepository(context: context)
/// let theme = try Theme(title: "Física", helpLevel: 3, colorKey: "LightCyan")
/// try repository.add(theme)
/// ```
struct ThemeRepository {
    private let context: ModelContext
    
    /// Cria o repositório com o contexto que será usado para acessar os temas.
    ///
    /// - Parameter context: O contexto do SwiftData usado nas leituras e gravações.
    init(context: ModelContext) {
        self.context = context
    }
    
    /// Insere um tema no contexto e salva as alterações.
    ///
    /// - Parameter theme: O tema de estudo que será cadastrado.
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    func add(_ theme: Theme) throws {
        try context.transaction {
            context.insert(theme)
        }
    }
    
    /// Registra uma sessão de estudo no tema, com a duração em segundos.
    func addStudySession(to theme: Theme, duration: TimeInterval, source: StudySessionSource = .manual) throws {
        guard duration.isFinite, duration > 0 else {
            throw ThemeRepositoryError.invalidStudyDuration
        }

        if source == .manual, !(60...TimeInterval(23 * 3600 + 59 * 60)).contains(duration) {
            throw ThemeRepositoryError.invalidStudyDuration
        }

        try context.transaction {
            let session = StudySession(duration: duration)
            context.insert(session)
            theme.studySessions.append(session)
            if source == .timer {
                theme.timerAccumulatedTime = 0
                theme.timerStartedAt = nil
            }
        }
    }
    
    /// Salva o estado atual do cronômetro associado ao tema.
    func saveTimerState(for theme: Theme, accumulatedTime: TimeInterval, startedAt: Date?
    ) throws {
        try context.transaction {
            theme.timerAccumulatedTime = accumulatedTime
            theme.timerStartedAt = startedAt
            if startedAt == nil, accumulatedTime == 0, let goal = theme.timerGoalDuration,
               theme.recordedStudyTime < goal || theme.recordedStudyTime == 0 {
                theme.timerGoalDuration = nil
            }
        }
    }
    
    /// Grava a edição do tema e exclui as avaliações retiradas na mesma transação.
    func update(_ theme: Theme, changes: () throws -> Void) throws {
        try context.transaction {
            let previousExams = theme.exams
            try changes()
            for exam in previousExams where !theme.exams.contains(exam) {
                context.delete(exam)
            }
        }
    }

    /// Busca todos os temas de estudo, sem filtro ou ordenação explícita.
    ///
    /// - Returns: Retorna os temas encontrados. Se nenhum estiver cadastrado,
    ///   retorna um array vazio.
    /// - Throws: Lança um erro do SwiftData se a busca falhar.
    func fetchAll() throws -> [Theme] {
        let search = FetchDescriptor<Theme>()
        let themes = try context.fetch(search)
        return themes
    }
    
    /// Grava todas as alterações pendentes no contexto.
    ///
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    func save() throws {
        try context.save()
    }
    
    /// Deleta do contexto um tema
    ///
    /// - Parameter theme: O tema de estudo que será apagado.
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    ///  > Attention: Deletar um tema deleta as avaliações vinculadas a ele, pois estão configuradas como uma relação de cascata
    func delete(theme: Theme) throws {
        try context.transaction {
            context.delete(theme)
        }
    }
    
    /// Remove uma avaliação existente de um tema
    ///
    ///  - Parameter exam: Recebe uma avaliação que será removida.
    ///  - Parameter from theme: Indica de qual Tema a avaliação será removida
    ///  - Throws: Lança um erro caso a avaliação não seja encontrada
    ///  bem como se falhar para salvar o contexto no SwiftData.
    func removeExam(_ exam: Exam, from theme: Theme) throws {
        guard let index = theme.exams.firstIndex(of: exam) else { throw ThemeRepositoryError.examNotFound }
        
        theme.exams.remove(at: index)
        context.delete(exam)
        
        try save()
    }
}
