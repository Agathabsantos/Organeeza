//
//  MyRhythmViewModel.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 03/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class MyRhythmViewModel {
    private let userRepository: UserRepository
    private let themeRepository: ThemeRepository
    
    /// Dados carregados do banco.
    private(set) var user: User?
    private(set) var themes: [Theme] = []

    /// Ordem escolhida no filtro.
    var sortOrder = "Prioridade"

    init(userRepository: UserRepository, themeRepository: ThemeRepository) {
        self.userRepository = userRepository
        self.themeRepository = themeRepository
    }
    
    /// Busca o usuário e os temas salvos.
    func load() throws {
        user = try userRepository.fetchProfile()
        themes = try themeRepository.fetchAll()
    }
    
    // MARK: - Dados do card de resumo
    var userName: String {
        user?.name ?? "Usuário"
    }

    var studyDayCount: Int {
        user?.studyDayCount ?? 0
    }

    /// Tempo total do período: minutos por dia × quantidade de dias.
    var totalMinutes: Int {
        (user?.availableMinutesPerDay ?? 0) * studyDayCount
    }
    
    /// Soma o tempo de todas as sessões antes de converter para minutos completos.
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
    /// Temas na ordem escolhida no filtro.
    var sortedThemes: [Theme] {
        switch sortOrder {
        case "Nome":
            themes.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case "Data da prova":
            themes.sorted { (nextExamDate(of: $0) ?? .distantFuture) < (nextExamDate(of: $1) ?? .distantFuture) }
        default: // Prioridade: mais difícil primeiro
            themes.sorted { $0.helpLevel > $1.helpLevel }
        }
    }

    /// Data da próxima avaliação do tema (ou nil, se não tiver).
    func nextExamDate(of theme: Theme) -> Date? {
        let today = Calendar.current.startOfDay(for: .now)
        return theme.exams.map(\.date).filter { $0 >= today }.min()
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
    
    /// Calcula a parcela do tempo de todo o período destinada ao tema, em minutos.
    ///
    /// Multiplica ``totalMinutes`` pelo nível de ajuda do tema e divide pela soma dos níveis dos temas carregados. A divisão inteira descarta a fração de minuto de cada tema, de modo que a soma das sugestões pode ficar abaixo do total. Se a soma dos níveis for zero, retorna zero.
    func suggestedMinutes(for theme: Theme) -> Int {
        let totalWeight = themes.reduce(0) { $0 + $1.helpLevel }
        guard totalWeight > 0 else { return 0 }
        return totalMinutes * theme.helpLevel / totalWeight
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
