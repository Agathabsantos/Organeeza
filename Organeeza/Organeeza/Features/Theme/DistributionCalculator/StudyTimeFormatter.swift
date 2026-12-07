//
//  StudyTimeFormatter.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 06/12/26.
//

import Foundation

/// Formatação dos tempos em minutos para apresentação na interface.
enum StudyTimeFormatter {

    /// Converte minutos em horas e minutos, quando necessário.
    ///
    /// - Parameter minutes: Tempo total em minutos.
    /// - Returns: Tempo formatado para aparecer pro usuário.
    static func format(_ minutes: Int) -> String {

        guard minutes >= 0 else {
            return "Tempo inválido"
        }

        let hours = minutes / 60
        let remainingMinutes = minutes % 60 //descobre quantos min sobraram depois que retira as horas exatas

        //Quando o tempo é menor que 1 hora.
        if hours == 0 {
            return "\(minutes)min"
        }

        //Quando o tempo corresponde a horas exatas.
        if remainingMinutes == 0 {
            return "\(hours)h"
        }

        // Quando existem horas e minutos.
        return "\(hours)h\(remainingMinutes)min"
    }
}
