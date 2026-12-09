//
//  EditProfileViewModel.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 03/12/26.
//

import Foundation
import Observation

/// Indica que o perfil a editar não foi encontrado.
///
/// A confirmação em `EditProfileViewModel.save()` pode lançar `userNotFound` quando nenhum perfil foi
/// carregado.
enum EditProfileError: Error {
    case userNotFound
}

/// Carrega o perfil em campos editáveis e converte as horas e os minutos do formulário para a unidade
/// gravada no banco.
///
/// Crie `EditProfileViewModel(repository: repository)` ao abrir a edição. A sheet altera o rascunho e
/// chama `try viewModel.save()` ao confirmar.
@MainActor
@Observable
final class EditProfileViewModel {
    private let repository: UserRepository
    /// Usuário que está sendo editado.
    private var user: User?

    // Campos que a tela edita
    var name = ""
    var days = ""
    var hours = 0
    var minutes = 0
    var selectedAvatar: Avatar = .lightTerracota

    /// Quantidade de dias convertida para número.
    var studyDayCount: Int {
        Int(days) ?? 0
    }

    /// Tempo por dia convertido para minutos.
    var availableMinutesPerDay: Int {
        hours * 60 + minutes
    }

    /// O check só funciona com tudo preenchido.
    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
        && studyDayCount > 0
        && availableMinutesPerDay > 0
    }

    /// Busca o usuário salvo e preenche os campos com os dados atuais.
    init(repository: UserRepository) {
        self.repository = repository

        if let user = try? repository.fetchProfile() {
            self.user = user
            name = user.name
            days = String(user.studyDayCount)
            hours = user.availableMinutesPerDay / 60
            minutes = user.availableMinutesPerDay % 60
            selectedAvatar = user.avatar
        }
    }

    /// Atualiza o perfil com os valores dos campos.
    func save() throws {
        guard let user else { throw EditProfileError.userNotFound }

        try repository.update(
            user: user,
            name: name,
            studyDayCount: studyDayCount,
            availableMinutesPerDay: availableMinutesPerDay,
            avatar: selectedAvatar
        )
    }
}
