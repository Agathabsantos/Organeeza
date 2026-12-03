//
//  FormStyle.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Onde o formulário está: direto na tela ou dentro de uma sheet.
/// Cada lugar usa cores diferentes nos campos.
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

extension EnvironmentValues {
    /// Estilo do formulário atual. O padrão é `.view`.
    @Entry var formStyle: FormStyle = .view
}
