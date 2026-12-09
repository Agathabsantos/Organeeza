//
//  UserRepository.swift
//  Organeeza
//
//  Created by Pedro Canute on 30/11/26.
//

import SwiftData

/// Indica a tentativa de cadastrar um segundo perfil no banco local.
///
/// A criação pelo `UserRepository` lança `userAlreadyExists` quando já existe um perfil. Para editar o
/// cadastro existente, use o método de atualização.
enum UserRepositoryError: Error {
    case userAlreadyExists
}

/// Centraliza a criação, a consulta e o salvamento do perfil local do estudante.
/// A criação admite um único perfil. Na edição, o repositório valida os dados antes de alterar o perfil carregado e salva os campos junto com a chave do avatar.
///
/// Crie `UserRepository(context: modelContext)` na raiz do fluxo e passe-o à view model de cadastro ou
/// de edição de perfil.
struct UserRepository {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    /// Busca o perfil local do estudante para recuperar os dados do cadastro.
    ///
    /// - Returns: Retorna o perfil salvo ou `nil` se o estudante ainda não concluiu o cadastro.
    /// - Throws: Lança um erro do SwiftData se a consulta falhar.
    func fetchProfile() throws -> User? {
        var search = FetchDescriptor<User>()
        search.fetchLimit = 1
        let user = try context.fetch(search)
        return user.first
    }
    
    /// Cria um usuário e o insere no contexto do SwiftData, armazenando-o localmente.
    /// - Parameter name: Recebe o nome digitado pelo usuário para criação do perfil.
    /// - Parameter studyDayCount: Recebe a quantidade de dias inteiros, que o usuário selecionou para organizar sua distribuição em dias de estudo.
    /// - Parameter availableMinutesPerDay: Recebe as horas (em minutos) disponíveis por dia de estudo.
    /// - Throws: `UserRepositoryError.userAlreadyExists` se já houver um perfil,
    ///   ou um erro do SwiftData se a consulta ou o salvamento falhar.
    func create(name: String, studyDayCount: Int, availableMinutesPerDay: Int) throws {
        if try fetchProfile() != nil {
            throw UserRepositoryError.userAlreadyExists
        }
        
        let user = try User(name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay)
        context.insert(user)
        try save()
    }
    
    /// Atualiza os dados do usuário no SwiftData
    func update(user: User, name: String, studyDayCount: Int, availableMinutesPerDay: Int, avatar: Avatar) throws {
        let trimmedName = try User.validate(name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay)
        
        user.name = trimmedName
        user.studyDayCount = studyDayCount
        user.availableMinutesPerDay = availableMinutesPerDay
        user.avatarKey = avatar.rawValue
        
        try save()
    }
    
    /// Grava todas as alterações pendentes no contexto.
    ///
    /// - Throws: Lança um erro do SwiftData se o salvamento falhar.
    func save() throws {
        try context.save()
    }   
}
