//
//  OrganeezaApp.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 25/11/26.
//

import SwiftUI
import SwiftData

/// Ponto de entrada do app iOS. Abre o banco de dados e fornece o mesmo contêiner às telas.
///
/// O SwiftUI inicia este tipo por meio de `@main`. Ao reativar o app, ele também solicita a limpeza das
/// Live Activities de sessões que já terminaram.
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
            AppRootView()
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
