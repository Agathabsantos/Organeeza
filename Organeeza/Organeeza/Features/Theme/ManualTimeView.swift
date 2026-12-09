//
//  ManualTimeView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 28/11/26.
//

import SwiftUI

/// Tela de exemplo que recebe um tema e exibe o título de tempo manual.
///
/// Para visualizar o esboço, use `ManualTimeView(theme: theme)`. O lançamento usado pelo cronômetro é
/// feito em `TimePickerSheet`.
struct ManualTimeView: View {
    let theme: Theme

    var body: some View {
        Text("Tempo manual")
    }
}
