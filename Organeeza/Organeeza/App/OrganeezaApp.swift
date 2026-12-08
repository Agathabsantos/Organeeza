//
//  OrganeezaApp.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 25/11/26.
//

import SwiftUI
import SwiftData

@main
struct OrganeezaApp: App {
    let container: ModelContainer
    
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("didOnboard") private var didOnboard = false
    
    init() {
        let schema = Schema([User.self, Theme.self, Exam.self, StudySession.self])
        
        do {
            container = try ModelContainer(for: schema)
        } catch {
            fatalError("Erro ao abrir o banco de dados do Organeeza: \(error)")
        }
    }
     
    var body: some Scene {
        WindowGroup {
            
            if didOnboard {
                AppTabView()
            } else {
                WelcomeView(
                    onBoardingViewModel: OnboardingViewModel(
                        repository: UserRepository(context: container.mainContext)
                    )
                ){
                    didOnboard = true
                }
            }
        }
        .modelContainer(container)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active {
                StudyTimerLiveActivity.removeOrphanedActivities(
                    repository: ThemeRepository(context: container.mainContext)
                )
            }
        }
    }
}
