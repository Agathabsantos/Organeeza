//
//  ThemeRepository.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData

enum ThemeRepositoryError: Error {
    case examNotFound
}

/// Um Repository centraliza o cadastro e a consulta de temas de estudo no SwiftData.
///
/// A ViewModel deve usar este repositório para salvar e buscar instâncias de
/// ``Theme``. O repositório recebe um `ModelContext` e cuida das
/// operações de persistência, como inserir um tema e executar uma busca.
///
/// ## Como usar o Repository em uma ViewModel
///
/// A `ThemeViewModel` recebe o `ThemeRepository` no `init` e o guarda
/// para consultar e cadastrar temas ao longo do uso da tela.
///
/// Quando a tela abre, ela chama `loadThemes()`. A ViewModel usa
/// `repository.fetchAll()` para buscar os temas salvos e atribui o
/// resultado à propriedade `themes`, que a tela lê para montar a lista.
///
/// Quando o estudante cadastra um tema, `addTheme(_:)` usa
/// `repository.add(_:)` para salvá-lo. Após o salvamento, a ViewModel chama
/// `loadThemes()` novamente para incluir o novo tema na lista exibida.
///
/// ```swift
///
///     private let repository: ThemeRepository
///     private(set) var themes: [Theme] = []
///
///     init(repository: ThemeRepository) {
///         self.repository = repository
///     }
///
///     func loadThemes() throws {
///         themes = try repository.fetchAll()
///     }
///
///     func addTheme(_ theme: Theme) throws {
///         try repository.add(theme)
///         try loadThemes()
///     }
///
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
        context.delete(theme)
        try save()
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
