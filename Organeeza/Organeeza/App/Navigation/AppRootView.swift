//
//  AppRootView.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 08/12/26.
//

import SwiftUI
import SwiftData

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
                    nanoseconds: 2_500_000_000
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
