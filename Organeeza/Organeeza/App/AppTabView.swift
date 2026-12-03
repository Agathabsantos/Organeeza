//
//  AppTabView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 25/11/26.
//

import SwiftUI

struct AppTabView: View {
    var body: some View {
        TabView {
            Tab("Temas", systemImage: "target"){
                ThemeCoordinatorView()
            }
            Tab("Meu ritmo", systemImage: "waveform.path.ecg"){
                MyRhythmView()
            }
        }
        .tint(Color("ButtonColor"))
    }
}

#Preview {
    AppTabView()
}
