//
//  StudyCalculator.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 03/12/26.
//

import SwiftUI
import Foundation

struct StudyCalculator {
    
    //EXEMPLO DE COMO CHAMAR TUDO DEPOIS (mary vai fazer a documentacao bonitinha depois!)
    //let feedback = studyCalculator.generateStudyPlan(
     //   themes: themes,
     //   studyDayCount: 2 (dias),
     //   availableMinutesPerDay: 240 (horas ja transfrmadas em min)
    //)
    
    let rules: DistributionRules
    
    init (rules: DistributionRules = DistributionRules()) {
        self.rules = rules
    }
    
    ///Função que pega o dia de entrega mais próximo do atual.
    //   .min(by: { $0 < $1 }) vai comparando um elemento com seu proximo e validando qual é o menor
    
    func getNextDay(examDates: [Date], todaysDate: Date, calendar: Calendar) -> Date? {
        
        let referenceDate = calendar.startOfDay(for: todaysDate)
        
        return examDates
            .filter {
                calendar.startOfDay(for: $0) >= referenceDate
            }
            .min()
    }
    
    ///Calculo da quantidade de dias desde o dia atual ate o dia mais proximo (intervalo)
    
    func quantityDays(todaysDate: Date, nextDay: Date, calendar: Calendar) -> Int? {
        
        let referenceDate = calendar.startOfDay(for: todaysDate)
        let examDate = calendar.startOfDay(for: nextDay)

        
        return calendar.dateComponents(
            [.day], from: referenceDate, to: examDate
        ).day
        
    }
    
    ///Para calcular o peso de urgencia da proxima entrega
    func calculateUrgency (examDates: [Date], todaysDate: Date, calendar: Calendar) -> Double {
        
        guard let nextDay = getNextDay(examDates: examDates, todaysDate: todaysDate, calendar: calendar)
                else {
            return rules.bonusUrgency(for: nil)
        }
        
        //qntos dias faltam
        let days = quantityDays(todaysDate: todaysDate, nextDay: nextDay, calendar: calendar)
        
        return rules.bonusUrgency(for: days)
    }
    
    ///Calculando a proridade (peso do nível da dificuldade + peso do intervalo da próxima entrega + bônus de prioridade (se tiver)
    
    func calculatePriority (helpLevel: Int, examDates: [Date], isManuallyPriorized: Bool, todaysDate: Date = .now, calendar: Calendar = .current ) -> Double? {
        
        guard let breakdown = calculatePriorityComponents(
               helpLevel: helpLevel,
               examDates: examDates,
               isManuallyPrioritized: isManuallyPriorized,
               referenceDate: todaysDate,
               calendar: calendar
           ) else {
               return nil
           }

           return breakdown.totalScore
        
    }
    
    ///Calcula o tempo total inserido pelo usuário (multiplica os dias e os minutos inseridos)
    
    func calculateTotalAvailableMinutes(studyDayCount: Int, availableMinutesPerDay: Int) -> Int {
        
        return studyDayCount * availableMinutesPerDay
    }
    
    /// Distribui os minutos para os temas
    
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
    
    //Início da definição de como as informações serão apresentadas e direciondas dada as funções criadas acima
    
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
    
    //Responsável por agrupar as informações. Quando formos ordenar por prioridade, por exemplo, não somente o array da prioridade de cada tema será ordenado, mas sim tudo relacionado a cada tema.
    
    private func calculatePriorityComponents(
        helpLevel: Int,
        examDates: [Date],
        isManuallyPrioritized: Bool,
        referenceDate: Date,
        calendar: Calendar
    ) -> PriorityComponents? {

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
    
    private struct ScoredTheme {

        let input: ThemePlanningInput
        let priority: PriorityComponents

    }
    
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
