//
//  DifficultyLevel 2.swift
//  Organeeza
//
//  Created by Pedro Canute on 07/12/26.
//


/// Relaciona os níveis de ajuda de 1 a 5 às imagens de dificuldade usadas no seletor e nos cards.
///
/// Converta o número salvo com `DifficultyLevel(rawValue: theme.helpLevel)`. Quando houver valor, use
/// `imageName` para carregar a imagem.
enum DifficultyLevel: Int, CaseIterable {
    case veryEasy = 1
    case easy
    case moderate
    case hard
    case veryHard

    var imageName: String {
        "Difficulty\(rawValue)"
    }
}