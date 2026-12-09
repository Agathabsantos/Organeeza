//
//  AppRootView.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 08/12/26.
//

import SwiftUI
import SwiftData

/// Escolhe o fluxo inicial do app. Exibe a animação de abertura e consulta a preferência `didOnboard`
/// para apresentar o cadastro ou as abas.
///
/// Use `AppRootView()` no `WindowGroup` que recebe o contêiner do SwiftData.
struct AppRootView: View {

    @AppStorage("didOnboard") private var didOnboard = false

    @Environment(\.modelContext) private var modelContext

    @State private var showSplash = true

    var body: some View {

        Group {

            if showSplash {

                SplashView()
                    .transition(.opacity)

            } else if didOnboard {

                AppTabView()
                    .transition(.opacity)

            } else {

                WelcomeView(
                    onBoardingViewModel: OnboardingViewModel(
                        repository: UserRepository(context: modelContext)
                    )
                ) {
                    didOnboard = true
                }
                .transition(.opacity)

            }
        }
        .task {

            do {
                try await Task.sleep(
                    nanoseconds: 1_500_000_000
                )
            } catch {
                return
            }

            withAnimation(.easeInOut(duration: 0.5)) {
                showSplash = false
            }
        }
    }
}

#Preview {
    AppRootView()
}
