//
//  FormStyle.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Define a paleta dos campos conforme o formulário esteja na tela principal ou em uma sheet.
///
/// Na raiz do formulário modal, aplique `.environment(\.formStyle, .sheet)`. Os campos descendentes
/// consultam o estilo para desenhar o fundo e a borda.
enum FormStyle {
    case view
    case sheet

    /// Cor de fundo dos campos.
    var fieldColor: Color {
        self == .sheet ? Color("TextFieldColorSheet") : Color("TextFieldColorView")
    }

    /// Cor da borda dos campos.
    var borderColor: Color {
        self == .sheet ? Color("TextFieldColorBorderSheet") : Color("TextFieldBorderColorView")
    }
}

/// Disponibiliza o estilo compartilhado pelos campos de formulário no ambiente SwiftUI.
///
/// Leia `@Environment(\.formStyle)` em um campo. O valor padrão é `.view`.
extension EnvironmentValues {
    /// Estilo do formulário atual. O padrão é `.view`.
    @Entry var formStyle: FormStyle = .view
}
