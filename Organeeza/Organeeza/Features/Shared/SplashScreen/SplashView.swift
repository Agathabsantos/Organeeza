//
//  SplashView.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//


import SwiftUI

/// Tela animada que aparece durante a abertura do app.
///
/// A raiz exibe `SplashView()` enquanto decide quando apresentar o cadastro ou as abas. A própria view
/// mantém o estado visual dos hexágonos.
struct SplashView: View {
    
    @State private var viewModel = SplashViewModel()

var body: some View {
    GeometryReader { geometry in
        
        let yellowHeight = geometry.size.height
        
        ZStack(alignment: .top) {

            Color("LightYellow")
                .ignoresSafeArea()

                // Hexágonos
                ForEach(viewModel.hexagons) { hexagon in
                    Image("LighterEx")
                        .resizable()
                        .scaledToFit()
                        .frame(width: hexagon.size)
                        .opacity(viewModel.showHexagons ? hexagon.opacity : 0)
                        .rotationEffect(.degrees(hexagon.rotation))
                        .offset(y: viewModel.showHexagons ? 0 : 120)
                        .position(
                            x: geometry.size.width * hexagon.x,
                            y: yellowHeight * hexagon.y
                        )
                        .animation(
                            .spring(
                                response: 1.0,
                                dampingFraction: 0.72
                            )
                            .delay(hexagon.delay),
                            value: viewModel.showHexagons
                        )
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .onAppear {
                viewModel.showHexagons = true
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    SplashView()
}
