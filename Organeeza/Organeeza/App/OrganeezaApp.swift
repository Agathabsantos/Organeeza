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
    
    init() {
        let schema = Schema([User.self, Objective.self, Exam.self])
        
        do {
            container = try ModelContainer(for: schema)
        } catch {
            fatalError("Erro ao abrir o banco de dados do Organeeza: \(error)")
        }
    }
     
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
