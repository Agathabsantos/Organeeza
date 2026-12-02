//  ThemeFormViewModel.swift
//  Organeeza
//
//  Created by Pedro Canute on 01/12/26.
//

import Foundation
import Observation

/// Dados que ainda faltam para concluir o formulário.
enum ThemeFormError: LocalizedError {
    case missingColor
    case missingExam
    case missingExamTitle
}

/// Guarda os campos da tela de criação e edição de um tema.
///
/// A View altera os campos enquanto a pessoa digita. Ao confirmar, chama
/// ``save()``. Para cancelar, basta fechar a tela.
@MainActor
@Observable
final class ThemeFormViewModel {
    private let repository: ThemeRepository
    private var theme: Theme?

    // Cada cópia editável aponta para a avaliação que deve atualizar ao salvar.
    private var originals: [Exam: Exam] = [:]

    var title = ""
    var helpLevel = 1
    var colorKey = ""
    private(set) var includesExams = false
    private(set) var examsList: [Exam] = []

    var isEditing: Bool { theme != nil }

    /// Indica se o botão de salvar pode ser habilitado com os valores atuais.
    var canSave: Bool { (try? validate()) != nil }

    /// Sem um tema, abre um formulário vazio. Com um tema, carrega os campos para edição.
    init(repository: ThemeRepository, theme: Theme? = nil) {
        self.repository = repository
        self.theme = theme

        if let theme {
            title = theme.title
            helpLevel = theme.helpLevel
            colorKey = theme.colorKey
            includesExams = theme.hasExam
            loadExams(from: theme)
        }
    }

    /// Ao ligar o toggle, abre a primeira linha. Ao desligar, mantém o que foi digitado
    /// para que a pessoa possa ligar novamente enquanto preenche o formulário.
    func setIncludesExams(_ enabled: Bool) {
        includesExams = enabled
        if enabled && examsList.isEmpty {
            addExam()
        }
    }

    /// Abre uma linha em branco. O campo de texto preenche o título e o seletor altera a data.
    func addExam() {
        examsList.append(Exam(title: "", date: .now))
    }

    /// Retira a linha do formulário. A exclusão no banco acontece ao salvar.
    func removeExam(_ exam: Exam) {
        examsList.removeAll { $0 == exam }
        originals[exam] = nil
    }

    /// Cria o tema ou atualiza o que foi aberto. Com o toggle desligado, salva sem avaliações.
    /// - Throws: Um erro de validação ou de gravação. A View pode manter a tela aberta para correção.
    func save() throws {
        let name = try validate()
        let savedTheme: Theme

        if let theme {
            try repository.update(theme) {
                theme.title = name
                theme.helpLevel = helpLevel
                theme.colorKey = colorKey
                theme.exams = examsForSaving()
            }
            savedTheme = theme
        } else {
            savedTheme = try Theme(title: name, helpLevel: helpLevel, colorKey: colorKey, exams: examsForSaving())
            try repository.add(savedTheme)
            theme = savedTheme
        }

        title = name
        loadExams(from: savedTheme)
    }

    /// Confere os campos e devolve o título do tema sem espaços nas pontas.
    private func validate() throws -> String {
        let name = try Theme.validate(title: title, helpLevel: helpLevel)
        if colorKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw ThemeFormError.missingColor
        }

        if includesExams {
            if examsList.isEmpty { throw ThemeFormError.missingExam }
            for exam in examsList {
                if exam.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    throw ThemeFormError.missingExamTitle
                }
            }
        }
        return name
    }

    // Exam é uma classe. Copiamos nome e data para que digitar e cancelar preserve o original.
    private func loadExams(from theme: Theme) {
        examsList = []
        originals = [:]
        
        for original in theme.exams {
            let copy = Exam(title: original.title, date: original.date)
            examsList.append(copy)
            originals[copy] = original
        }
    }

    private func examsForSaving() -> [Exam] {
        guard includesExams else { return [] }

        var exams: [Exam] = []
        
        for row in examsList {
            let exam = originals[row] ?? row
            exam.title = row.title.trimmingCharacters(in: .whitespacesAndNewlines)
            exam.date = row.date
            exams.append(exam)
        }
        return exams
    }
}
