//
//  StudyCalculator.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 03/12/26.
//

import SwiftUI
import Foundation

/// Responsável por realizar os cálculos necessários para gerar
/// recomendações de organização da rotina do usuário, dado as informações fornecidas de quantidade de dias e horas disponíveis por dia.
///
/// A calculadora utiliza de  três critérios para determinar a prioridade de cada tema:
/// - Dificuldade informada pelo usuário;
/// - Urgência, determinada pela proximidade da próxima avaliação;
/// - Prioridade manual, que aumenta em 25% a soma da dificuldade e da urgência.
///
/// Após classificar os temas, distribui o tempo disponível proporcionalmente aos pesos de dificuldade, garantindo que todos os minutos sejam corretamente distribuidos.
///
/// - Important: A prioridade determina a ordem de atenção dos temas,
/// enquanto a dificuldade determina a quantidade de tempo recomendada.
///
/// Use
/// `StudyCalculator().generateStudyPlan(themes: inputs, studyDayCount: 3, availableMinutesPerDay: 120)`
/// quando já tiver os dados em `ThemePlanningInput`. Com modelos do SwiftData, a conversão é feita por
/// `GenerateStudyPlanUseCase`.
struct StudyCalculator {
    
    //EXEMPLO DE COMO CHAMAR TUDO DEPOIS (mary vai fazer a documentacao bonitinha depois!)
    //let feedback = studyCalculator.generateStudyPlan(
     //   themes: themes,
     //   studyDayCount: 2 (dias),
     //   availableMinutesPerDay: 240 (horas ja transfrmadas em min)
    //)
    
    let rules: DistributionRules
    
    /// Inicializa a calculadora com as regras de distribuição utilizadas
    /// nos cálculos de prioridade e alocação de tempo.
    ///
    /// - Parameter rules: Conjunto de pesos e bônus que guiam os cálculos. Utiliza as regras padrão
    ///   definidas em `DistributionRules`.
    
    init (rules: DistributionRules = DistributionRules()) {
        self.rules = rules
    }
    
/// Identifica a avaliação com a data mais próxima do dia atual.
///
/// Antes da comparação, as datas são normalizadas com `startOfDay(for:)`, desconsiderando horários, levando em conta somente o dia.
///
/// A filtragem é feita com `filter`, enquanto `min()` seleciona a menor data cronológica entre as avaliações restantes.
///
/// - Parameters:
///   - examDates: Datas das avaliações/entregas cadastradas pelo usuário para o tema.
///   - todaysDate: Data utilizada como referência para o planejamento.
///   - calendar: Calendário utilizado para normalizar e comparar as datas.
///
/// - Returns: A data da avaliação mais próxima ou `nil` caso
///   não existam.
///
    
    func getNextDay(examDates: [Date], todaysDate: Date, calendar: Calendar) -> Date? {
        
        let referenceDate = calendar.startOfDay(for: todaysDate)
        
        return examDates
            .filter {
                calendar.startOfDay(for: $0) >= referenceDate
            }
            .min()
    }
    
/// Calcula a quantidade de dias entre a data de referência (dia atual) e a data da avaliação/entrega mais próxima obtida com `getNextDay()`.
///
/// Utiliza `Calendar.dateComponents` para obter a diferença em dias.
/// Ambas as datas são normalizadas com `startOfDay(for:)`, evitando
/// que os horários influenciem o resultado, assim como na função `getNextDay`
///
/// - Parameters:
///   - todaysDate: Data inicial utilizada como referência (dia atual).
///   - nextDay: Data da avaliação que será considerada.
///   - calendar: Calendário utilizado nos cálculos.
///
/// - Returns: Quantidade de dias entre as duas datas.
///   Retorna `nil` caso o calendário não consiga fornecer esse componente.
    
    func quantityDays(todaysDate: Date, nextDay: Date, calendar: Calendar) -> Int? {
        
        let referenceDate = calendar.startOfDay(for: todaysDate)
        let examDate = calendar.startOfDay(for: nextDay)

        
        return calendar.dateComponents(
            [.day], from: referenceDate, to: examDate
        ).day
        
    }
    
/// Calcula o bônus de urgência de um tema de acordo com a proximidade da sua próxima avaliação/entrega.
///
/// Primeiro, utiliza `getNextDay()` para identificar a entrega mais próxima.
/// Depois, chama `quantityDays()` para descobrir quantos dias faltam.
/// Por fim, consulta `DistributionRules.bonusUrgency(for:)`
/// para obter o bônus correspondente.
///
/// - Parameters:
///   - examDates: Datas das avaliações inseridas dentro do tema.
///   - todaysDate: Data inicial utilizada como referência (dia atual).
///   - calendar: Calendário utilizado nos cálculos.
///
/// - Returns: Bônus de urgência correspondente:
///   - 1.00 para entregas de hoje até 3 dias.
///   - 0.50 para entregas entre 4 e 7 dias.
///   - 0.25 para entregas entre 8 e 14 dias.
///   - 0.00 para entregas a partir de 15 dias ou inexistentes.
///
    func calculateUrgency (examDates: [Date], todaysDate: Date, calendar: Calendar) -> Double {
        
        guard let nextDay = getNextDay(examDates: examDates, todaysDate: todaysDate, calendar: calendar)
                else {
            return rules.bonusUrgency(for: nil)
        }
        
        let days = quantityDays(todaysDate: todaysDate, nextDay: nextDay, calendar: calendar)
        
        return rules.bonusUrgency(for: days)
    }
    
/// Calcula a pontuação de prioridade de um tema.
///
/// A pontuação é formada pela soma de três componentes:
/// - Peso do nível da dificuldade.
/// - Bônus de urgência de uma próxima entrega.
/// - Bônus de prioridade inserido manualmente.
///
/// Para evitar duplicação das regras matemáticas definidas, utiliza-se `calculatePriorityComponents(_:)`.
///
/// Fórmula utilizada:
/// `Priority = Difficulty + Urgency + ManualPriority`.
///
/// - Parameters:
///   - helpLevel: Nível de dificuldade informado pelo usuário, de 1 a 5.
///   - examDates: Datas das avaliações inseridas dentro do tema.
///   - isManuallyPrioritized: Indica se o usuário marcou o tema como prioritário.
///   - todaysDate: Data inicial utilizada como referência (dia atual).
///   - calendar: Calendário utilizado nos cálculos.
///
/// - Returns: Pontuação total de prioridade ou `nil`

    func calculatePriority (helpLevel: Int, examDates: [Date], isManuallyPrioritized: Bool, todaysDate: Date = .now, calendar: Calendar = .current ) -> Double? {
        
        guard let breakdown = calculatePriorityComponents(
               helpLevel: helpLevel,
               examDates: examDates,
               isManuallyPrioritized: isManuallyPrioritized,
               referenceDate: todaysDate,
               calendar: calendar
           ) else {
               return nil
           }

           return breakdown.totalScore
        
    }
    
/// Calcula o tempo total disponível para o planejamento dada a quantidade de dias e horas informadas pelo usuário.
///
/// Multiplica a quantidade de dias selecionada pelo usuário pela quantidade de minutos disponíveis em cada dia.
///
/// - Parameters:
///   - studyDayCount: Quantidade de dias considerados no planejamento.
///   - availableMinutesPerDay: Disponibilidade diária, expressa em minutos.
///
/// - Returns: Total de minutos disponíveis durante todo o período.
///
  
    func calculateTotalAvailableMinutes(studyDayCount: Int, availableMinutesPerDay: Int) -> Int {
        
        return studyDayCount * availableMinutesPerDay
    }
    
/// Distribui os minutos disponíveis proporcionalmente ao nível de dificuldade de cada tema.
///
/// Cada nível de dificuldade é convertido em seu respectivo peso por meio de `DistributionRules.difficultyWeight(for:)`.
///
/// A quantidade de tempo distribuído para cada tema é calculada utilizando a seguinte fórmula:
///
/// `Tempo do tema = Tempo total * Peso de dificuldade individual do tema / Soma dos pesos de dificuldade dos temas`.
///
/// Como os resultados podem apresentar casas decimais, a distribuição utiliza o método dos maiores restos (Largest Remainder Method) para garantir que a soma dos minutos corresponda exatamente ao tempo disponível. O processo de arredondamento ocorre em três etapas:
///
/// 1. Arredonda inicialmente cada distribuição de tempo para os temas para baixo.
/// 2. Calcula quantos minutos restaram após os arredondamentos.
/// 3. Redistribui os minutos restantes para os temas com maiores restos decimais.
///
/// - Parameters:
///   - totalAvailableMinutes: Quantidade total de minutos disponíveis.
///   - helpLevels: Níveis de dificuldade dos temas.
///
/// - Returns: Array contendo os minutos recomendados para cada tema, preservando a ordem do array `helpLevels`.
///   Retorna `nil` caso o tempo disponível seja inválido ou algum nível de dificuldade não possua peso correspondente.
///   Retorna um array vazio caso não existam temas.
///
/// - Important: O peso de dificuldade define a proporção de minutos de cada tema. Se dois temas
///   tiverem o mesmo resto fracionário, o que vier primeiro em `helpLevels` recebe o minuto extra primeiro.
///   Ao gerar o plano, essa ordem corresponde à classificação por prioridade.
    
    func distributeMinutes(totalAvailableMinutes: Int, helpLevels: [Int]) -> [Int]? {

        guard totalAvailableMinutes > 0
        else {
            return nil
        }
        
        guard !helpLevels.isEmpty
        else {
            return []
        }

        var weights: [Double] = []

        for level in helpLevels {

            guard let weight = rules.difficultyWeight(for: level)
            else {
                return nil
            }

            weights.append(weight)
        }

        let totalWeight = weights.reduce(0, +) //reduce vai somando os elementos do array, comecando do 0

        let exactMinutesPerTheme = weights.map { weight in

            Double(totalAvailableMinutes) * weight / totalWeight
        }

        //Arredonda primeiramente para baixo.
        var allocatedMinutes = exactMinutesPerTheme.map {
            Int($0.rounded(.down)) //com o map, vai percorrer cada um dos minutos calculados para cada tema, os arredondando para baixo. Por exemplo, 106,666 viraria 106. Nisso, entretanto, podemos perder alguns minutos por que arredondamos para baixo
        }

        // Nessa parte, é feito o cálculo para saber exatamente quantos minutos foram perdidos por conta do arredondamento para baixo.
        let remainingMinutes = totalAvailableMinutes -
            allocatedMinutes.reduce(0, +)

        // Quando encontramos os minutos perdidos, precisamos redistribuir eles novamente. Serão redistribuidos para os temas com maiores valores decimais.
        let remainderOrder = exactMinutesPerTheme.indices.sorted {

            let firstRemainder = exactMinutesPerTheme[$0] -
                Double(allocatedMinutes[$0])

            let secondRemainder = exactMinutesPerTheme[$1] -
                Double(allocatedMinutes[$1])

            if firstRemainder != secondRemainder {
                return firstRemainder > secondRemainder
            }

            return $0 < $1
        }

        //Distribui os minutos restantes.
        for index in remainderOrder.prefix(remainingMinutes) {
            allocatedMinutes[index] += 1
        }

        return allocatedMinutes
    }
    
    /// Agrupa os componentes utilizados no cálculo da prioridade de um tema.
    ///
    /// Armazena separadamente o peso da dificuldade, o bônus de urgência,
    /// o bônus de prioridade manual e a data da próxima avaliação/entrega.
    ///
    /// A propriedade `totalScore` calcula a soma dos três componentes,
    /// fornecendo a pontuação final utilizada na classificação dos temas.
    private struct PriorityComponents {

        let difficultyWeight: Double
        let urgencyBonus: Double
        let manualPriorityBonus: Double
        let nextExamDate: Date?

        var totalScore: Double {
            difficultyWeight +
            urgencyBonus +
            manualPriorityBonus
        }
    }
    
    /// Calcula e reúne todos os componentes da pontuação de prioridade.
    ///
    /// Centraliza a obtenção dos pesos e bônus para que  `calculatePriority()` e `generateStudyPlan()` possam reutilizar a mesma implementação.
    ///
    /// - Parameters:
    ///   - helpLevel: Nível de dificuldade do tema.
    ///   - examDates: Datas das avaliações cadastradas.
    ///   - isManuallyPrioritized: Indica se o tema recebeu prioridade manual.
    ///   - referenceDate: Data utilizada como referência.
    ///   - calendar: Calendário utilizado na análise das datas.
    ///
    /// - Returns: Um `PriorityComponents` com todos os valores calculados,
    ///   ou `nil` caso o nível de dificuldade seja inválido.
    
    private func calculatePriorityComponents(helpLevel: Int, examDates: [Date], isManuallyPrioritized: Bool, referenceDate: Date, calendar: Calendar) -> PriorityComponents? {

        //Peso da dificuldade.
        guard let difficulty = rules.difficultyWeight(
            for: helpLevel
        ) else {
            return nil
        }

        //Bônus de urgência
        let urgency = calculateUrgency(
            examDates: examDates,
            todaysDate: referenceDate,
            calendar: calendar
        )

        //Bônus de prioridade manual
        let manualBonus = rules.manualPriorityBonus(
            for: difficulty + urgency,
            isPrioritized: isManuallyPrioritized
        )

        //Retorna todos os componentes do cálculo para a gente conseguir usar depois.
        return PriorityComponents(
            difficultyWeight: difficulty,
            urgencyBonus: urgency,
            manualPriorityBonus: manualBonus,
            nextExamDate: getNextDay(
                examDates: examDates,
                todaysDate: referenceDate,
                calendar: calendar
            )
        )
    }
    
    /// Associa um tema aos resultados de seu cálculo de prioridade.
    ///
    /// É utilizada durante a geração da recomendação para manter os dados originais de cada tema associados à respectiva pontuação e data da próxima avaliação.
    ///
    /// Permite ordenar os temas sem perder a correspondência entre suas informações e os resultados calculados.
    private struct ScoredTheme {

        let input: ThemePlanningInput
        let priority: PriorityComponents

    }
    
    /// Gera a recomendação completa, classificando todos os temas cadastrados e distribuindo o tempo disponível entre eles.
    ///
    /// Coordena as operações da calculadora, reunindo os resultados dos cálculos individuais em uma única recomendação. O processo é dividido em seis etapas:
    ///
    /// 1. Calcula o tempo total disponível a partir da quantidade
    ///    de dias e dos minutos disponíveis por dia.
    /// 2. Calcula os componentes de prioridade de cada tema.
    /// 3. Ordena os temas pela maior pontuação, utilizando a data da entrega mais próxima como critério de desempate.
    /// 4. Distribui os minutos proporcionalmente aos pesos de dificuldade.
    /// 5. Associa cada quantidade de minutos ao respectivo tema e registra sua posição na classificação.
    /// 6. Reúne os resultados em um `StudyPlanFeedback`.
    ///
    /// - Parameters:
    ///   - themes: Temas cadastrados, representados por `ThemePlanningInput`.
    ///   - studyDayCount: Quantidade de dias disponíveis para o planejamento.
    ///   - availableMinutesPerDay: Minutos disponíveis em cada dia.
    ///   - referenceDate: Data inicial utilizada como referência (dia atual).
    ///   - calendar: Calendário utilizado nos cálculos.
    ///
    /// - Returns: Um `StudyPlanFeedback` contendo o tempo total disponível
    ///   e a lista de temas ordenados, com suas pontuações e minutos
    ///   recomendados. Retorna `nil` caso o tempo total seja inválido.
    ///   
    /// - Note: Caso nenhum tema esteja cadastrado, retorna um planejamento
    ///   vazio, desde que o tempo disponível seja válido.
    
    func generateStudyPlan(themes: [ThemePlanningInput], studyDayCount: Int, availableMinutesPerDay: Int, referenceDate: Date = .now, calendar: Calendar = .current) -> StudyPlanFeedback? {

        //Calcula o tempo total
        let totalAvailableMinutes = calculateTotalAvailableMinutes(
            studyDayCount: studyDayCount,
            availableMinutesPerDay: availableMinutesPerDay
        )

        guard totalAvailableMinutes > 0 else {
            return nil
        }

        // Se não existem temas, retorna um planejamento vazio.
        guard !themes.isEmpty else {
            return StudyPlanFeedback(
                totalAvailableMinutes: totalAvailableMinutes,
                themes: []
            )
        }


        //Calcula a prioridade de cada tema
        var scoredThemes: [ScoredTheme] = []

        for theme in themes {

            guard let priority = calculatePriorityComponents(
                helpLevel: theme.helpLevel,
                examDates: theme.examDates,
                isManuallyPrioritized: theme.isManuallyPrioritized,
                referenceDate: referenceDate,
                calendar: calendar
            ) else {
                return nil
            }

            // Associa o tema à sua pontuação.
            let scoredTheme = ScoredTheme(
                input: theme,
                priority: priority
            )

            scoredThemes.append(scoredTheme)
        }


        //Ordena os temas por prioridade

        scoredThemes.sort { first, second in

            //Primeiro critério: maior pontuação.
            if first.priority.totalScore != second.priority.totalScore {
                return first.priority.totalScore >
                    second.priority.totalScore
            }

            //Segundo critério: entrega mais próxima.
            if let firstDate = first.priority.nextExamDate,
               let secondDate = second.priority.nextExamDate {

                let firstDay = calendar.startOfDay(for: firstDate)
                let secondDay = calendar.startOfDay(for: secondDate)

                if firstDay != secondDay {
                    return firstDay < secondDay
                }

            } else if first.priority.nextExamDate != nil {
                return true

            } else if second.priority.nextExamDate != nil {
                return false
            }
 
                return false
        }


        // Distribui os minutos proporcionalmente

        let orderedHelpLevels = scoredThemes.map {
            $0.input.helpLevel
        }

        guard let allocatedMinutes = distributeMinutes(
            totalAvailableMinutes: totalAvailableMinutes,
            helpLevels: orderedHelpLevels
        ) else {
            return nil
        }


        //Montando as recomendações individuais

        let recommendations = scoredThemes.enumerated().map {
            index, scoredTheme in

            ThemeRecommendation(
                id: scoredTheme.input.id,
                title: scoredTheme.input.title,
                priorityRank: index + 1,

                priorityScore: scoredTheme.priority.totalScore,

                difficultyWeight: scoredTheme.priority.difficultyWeight,
                urgencyBonus: scoredTheme.priority.urgencyBonus,
                manualPriorityBonus: scoredTheme.priority.manualPriorityBonus,

                nextExamDate: scoredTheme.priority.nextExamDate,

                recommendedMinutes: allocatedMinutes[index]
            )
        }

        return StudyPlanFeedback(
            totalAvailableMinutes: totalAvailableMinutes,
            themes: recommendations
        )
    }
    
    
}
