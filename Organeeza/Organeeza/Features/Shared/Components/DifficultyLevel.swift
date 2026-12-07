//
//  DifficultyLevel 2.swift
//  Organeeza
//
//  Created by Pedro Canute on 07/12/26.
//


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