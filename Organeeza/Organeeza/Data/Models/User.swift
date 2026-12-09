//
//  User.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftData
import Foundation

/// Identifica qual dado do perfil falhou na validação de nome, dias de estudo ou minutos disponíveis.
///
/// Trate esse erro ao criar ou atualizar um perfil pelo `UserRepository`.
enum UserError: Error {
    case invalidName
    case tooLongName
    case invalidDayCount
    case invalidAvailableMinutes
}

/// Identifica uma das imagens de perfil pelos nomes usados no catálogo de assets.
///
/// O perfil persiste a chave em `avatarKey`. Na interface, passe o valor convertido para
/// `ProfileAvatar(avatar: user.avatar)`.
enum Avatar: String, CaseIterable {
    case lightTerracota
    case lightGreen
    case lightOrange
    case lightTerracotaBackground
    case lightCyan
    case lightOrangeBackground
}

/// Representa o estudante e sua disponibilidade para estudar.
///
/// O cadastro grava um perfil por meio de `UserRepository`. O plano usa o produto de `studyDayCount` por
/// `availableMinutesPerDay` como orçamento de estudo em minutos.
@Model
final class User {
    var name: String
    var studyDayCount: Int
    var availableMinutesPerDay: Int
    var avatarKey: String = Avatar.lightTerracota.rawValue
    var avatar: Avatar {
        Avatar(rawValue: avatarKey) ?? .lightTerracota
    }
    
    
    /// Cria o perfil do estudante.
    ///
    /// - Parameters:
    ///   - name: O nome do estudante.
    ///   - studyDayCount: A quantidade de dias em que pretende estudar.
    ///   - availableMinutesPerDay: O tempo disponível em cada dia, em minutos,
    ///     para dividir entre todos os temas de estudo.
    init(name: String, studyDayCount: Int, availableMinutesPerDay: Int) throws {
        self.name = try Self.validate(name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay)
        self.studyDayCount = studyDayCount
        self.availableMinutesPerDay = availableMinutesPerDay
    }
    
    /// Valida o perfil tanto no cadastro quanto na edição. O nome deve ter de 1 a 100 caracteres após remover espaços e quebras de linha das pontas.
    ///
    /// - Returns: O nome normalizado para gravação.
    /// - Throws: ``UserError`` se o nome for inválido, se houver menos de um dia de estudo ou se a disponibilidade diária estiver fora de 1 a 1.439 minutos.
    static func validate(name: String, studyDayCount: Int, availableMinutesPerDay: Int) throws -> String {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            throw UserError.invalidName
        }
        guard trimmedName.count <= 100 else {
            throw UserError.tooLongName
        }
        
        guard studyDayCount > 0 else {
            throw UserError.invalidDayCount
        }
        
        guard (1..<1440).contains(availableMinutesPerDay) else {
            throw UserError.invalidAvailableMinutes
        }
        
        return trimmedName
    }
}
