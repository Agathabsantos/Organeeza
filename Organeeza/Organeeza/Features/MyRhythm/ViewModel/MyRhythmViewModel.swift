//
//  MyRhythmViewModel.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 03/12/26.
//

import Foundation
import Observation

/// Prepara o resumo do perfil, os totais de estudo e a lista de temas exibidos em Meu Ritmo.
///
/// Crie o modelo com os repositórios de usuário e tema e chame `try viewModel.load()`. A tela lê
/// `visibleThemes` para respeitar o filtro e a ordenação selecionados.
@MainActor
@Observable
final class MyRhythmViewModel {
    private let userRepository: UserRepository
    private let themeRepository: ThemeRepository
    private let generateStudyPlanUseCase: GenerateStudyPlanUseCase

    
    /// Dados carregados do banco.
    private(set) var user: User?
    private(set) var themes: [Theme] = []
    private(set) var studyPlan: StudyPlanFeedback?

    /// Ordem escolhida no filtro.
    var sortOrder = "Prioridade"
    /// Seleciona o grupo de temas visível na lista do Meu Ritmo.
    ///
    /// Atribua, por exemplo, `.completed` a `completionFilter`. O modelo compara o progresso de cada tema à
    /// recomendação do plano.
    enum CompletionFilter: String, CaseIterable {
        case all = "Todos"
        case incomplete = "Não concluídos"
        case completed = "Concluídos"
    }

    var completionFilter: CompletionFilter = .all

    init(userRepository: UserRepository, themeRepository: ThemeRepository, generateStudyPlanUseCase: GenerateStudyPlanUseCase = GenerateStudyPlanUseCase()) {
        self.userRepository = userRepository
        self.themeRepository = themeRepository
        self.generateStudyPlanUseCase = generateStudyPlanUseCase
    }
    
    /// Busca o usuário e os temas salvos.
    func load() throws {
        user = try userRepository.fetchProfile()
        themes = try themeRepository.fetchAll()
        updateStudyPlan()
    }

    func delete(theme: Theme) throws {
        try themeRepository.delete(theme: theme)
        themes.removeAll { $0 === theme }
        updateStudyPlan()
    }

    private func updateStudyPlan() {
        guard let user else {
            studyPlan = nil
            return
        }
        
        studyPlan = generateStudyPlanUseCase.execute(
            user: user,
            themes: themes
        )
    }
    
    // MARK: - Dados do card de resumo
    var userName: String {
        user?.name ?? "Usuário"
    }

    var studyDayCount: Int {
        user?.studyDayCount ?? 0
    }

    /// Meta do plano atual, em minutos. Por exemplo, sete dias de quatro horas dão uma meta de 1.680 minutos.
    var totalMinutes: Int {
        (user?.availableMinutesPerDay ?? 0) * studyDayCount
    }
    
    /// Total de minutos estudados em todo o histórico dos temas cadastrados, independentemente da data de registro.
    ///
    /// Entradas manuais e sessões do cronômetro entram na soma quando são salvas.
    /// A conversão para minutos ocorre após somar os segundos de todos os temas.
    /// Por exemplo, 40 segundos em Física e 40 em Química contam como um minuto no perfil.
    var totalStudiedMinutes: Int {
        var seconds: TimeInterval = 0

        for theme in themes {
            for session in theme.studySessions {
                seconds += session.duration
            }
        }

        return Int(seconds / 60)
    }

    var totalProgress: Double {
        guard totalMinutes > 0 else { return 0 }
        return min(Double(totalStudiedMinutes) / Double(totalMinutes), 1)
    }
    
    // MARK: - Lista de temas
    var visibleThemes: [Theme] {
        switch completionFilter {
        case .all: sortedThemes
        case .incomplete: sortedThemes.filter { progress(for: $0) < 1 }
        case .completed: sortedThemes.filter { progress(for: $0) >= 1 }
        }
    }

    /// Temas na ordem escolhida no filtro.
    var sortedThemes: [Theme] {
        switch sortOrder {
        case "Nome":
            return themes.sorted {
                $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }

        case "Data da prova":
            return themes.sorted {
                (nextExamDate(of: $0) ?? .distantFuture) <
                (nextExamDate(of: $1) ?? .distantFuture)
            }

        default:
            let ranks = Dictionary(
                uniqueKeysWithValues: (studyPlan?.themes ?? []).map {
                    ($0.id, $0.priorityRank)
                }
            )

            return themes.sorted {
                (ranks[$0.id] ?? Int.max) < (ranks[$1.id] ?? Int.max)
            }
        }
    }

    /// Data da próxima avaliação do tema
    func nextExamDate(of theme: Theme) -> Date? {
        studyPlan?.themes.first {$0.id == theme.id}?.nextExamDate
    }

    /// Texto embaixo do nome do tema.
    func subtitle(for theme: Theme) -> String {
        guard let date = nextExamDate(of: theme) else { return "Sem avaliações" }
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: .now), to: calendar.startOfDay(for: date)).day ?? 0
        return days == 0 ? "Prova hoje" : "Prova em \(days) dias"
    }

    /// Soma as sessões do tema e devolve o total em minutos completos.
    func studiedMinutes(for theme: Theme) -> Int {
        var totalSeconds: TimeInterval = 0

        for session in theme.studySessions {
            totalSeconds += session.duration
        }

        return Int(totalSeconds / 60)
    }
    
    /// Consulta no plano a duração total sugerida para o tema, em minutos.
    ///
    /// O plano divide os minutos disponíveis conforme os pesos de dificuldade e distribui os minutos
    /// que sobram do arredondamento. A consulta retorna zero quando o tema ainda não tem recomendação.
    func suggestedMinutes(for theme: Theme) -> Int {
        studyPlan?.themes.first{$0.id == theme.id}?.recommendedMinutes ?? 0
    }

    
    func progress(for theme: Theme) -> Double {
        let goal = suggestedMinutes(for: theme)
        guard goal > 0 else { return 0 }

        let studied = studiedMinutes(for: theme)
        return min(Double(studied) / Double(goal), 1)
    }

    /// Converte minutos em texto, como "4h" ou "2h30".
    func formatted(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h\(String(format: "%02d", m))"
    }
}
