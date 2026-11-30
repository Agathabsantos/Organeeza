//
//  ObjectiveRepository.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData


/// Um Repository centraliza o cadastro e a consulta de objetivos de estudo no SwiftData.
///
/// A ViewModel deve usar este repositório para salvar e buscar instâncias de
/// ``Objective``. O repositório recebe um `ModelContext` e cuida das
/// operações de persistência, como inserir um objetivo e executar uma busca.
///
/// ## Como usar o Repository em uma ViewModel
///
/// A `ObjectivesViewModel` recebe o `ObjectiveRepository` no `init` e o guarda
/// para consultar e cadastrar objetivos ao longo do uso da tela.
///
/// Quando a tela abre, ela chama `loadObjectives()`. A ViewModel usa
/// `repository.fetchAll()` para buscar os objetivos salvos e atribui o
/// resultado à propriedade `objectives`, que a tela lê para montar a lista.
///
/// Quando o estudante cadastra um objetivo, `addObjective(_:)` usa
/// `repository.add(_:)` para salvá-lo. Após o salvamento, a ViewModel chama
/// `loadObjectives()` novamente para incluir o novo objetivo na lista exibida.
///
/// ```swift
///
///     private let repository: ObjectiveRepository
///     private(set) var objectives: [Objective] = []
///
///     init(repository: ObjectiveRepository) {
///         self.repository = repository
///     }
///
///     func loadObjectives() throws {
///         objectives = try repository.fetchAll()
///     }
///
///     func addObjective(_ objective: Objective) throws {
///         try repository.add(objective)
///         try loadObjectives()
///     }
///
/// ```
struct ObjectiveRepository {
    private let context: ModelContext
    
    /// Cria o repositório com o contexto que será usado para acessar os objetivos.
    ///
    /// - Parameter context: O contexto do SwiftData usado nas leituras e gravações.
    init(context: ModelContext) {
        self.context = context
    }
    
    /// Insere um objetivo no contexto e salva as alterações.
    ///
    /// - Parameter objective: O objetivo de estudo que será cadastrado.
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    func add(_ objective: Objective) throws {
        context.insert(objective)
        try save()
    }
    
    /// Busca todos os objetivos de estudo, sem filtro ou ordenação explícita.
    ///
    /// - Returns: Retorna os objetivos encontrados. Se nenhum estiver cadastrado,
    ///   retorna um array vazio.
    /// - Throws: Lança um erro do SwiftData se a busca falhar.
    func fetchAll() throws -> [Objective] {
        let search = FetchDescriptor<Objective>()
        let objectives = try context.fetch(search)
        return objectives
    }
    
    /// Grava todas as alterações pendentes no contexto.
    ///
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    func save() throws {
        try context.save()
    }
    
    /// Deleta do contexto um objetivo
    ///
    /// - Parameter objective: O objetivo de estudo que será apagado.
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    ///  > Attention: Deletar um objetivo deleta as avaliações vinculadas a ele, pois estão configuradas como uma relação de cascata
    func delete(objective: Objective) throws {
        context.delete(objective)
        try save()
    }
}
