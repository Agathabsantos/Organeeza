//
//  DistributionRulesTests.swift
//  Organeeza
//
//  Created by Maria Clara Fernandes Bessa on 05/12/26.
//

import Testing
@testable import Organeeza

struct DistributionRulesTests {

    private let rules = DistributionRules()


    @Test func returnsCorrectDifficultyWeights() {

        #expect(rules.difficultyWeight(for: 1) == 1.00)
        #expect(rules.difficultyWeight(for: 2) == 1.25)
        #expect(rules.difficultyWeight(for: 3) == 1.50)
        #expect(rules.difficultyWeight(for: 4) == 1.75)
        #expect(rules.difficultyWeight(for: 5) == 2.00)
    }

    @Test func rejectsInvalidDifficultyLevel() {

        #expect(rules.difficultyWeight(for: 0) == nil)
        #expect(rules.difficultyWeight(for: 6) == nil)
    }

    @Test func returnsManualPriorityBonus() {

        #expect(
            rules.manualPriorityBonus(for: 2, isPrioritized: true) == 0.50
        )

        #expect(
            rules.manualPriorityBonus(for: 2, isPrioritized: false) == 0.00
        )
    }

    @Test func returnsCorrectUrgencyBonus() {

        //Entrega hoje ou em até 3 dias.
        #expect(rules.bonusUrgency(for: 0) == 1.00)
        #expect(rules.bonusUrgency(for: 3) == 1.00)

        //Entrega de 4 a 7 dias.
        #expect(rules.bonusUrgency(for: 4) == 0.50)
        #expect(rules.bonusUrgency(for: 7) == 0.50)

        //Entrega de 8 a 14 dias.
        #expect(rules.bonusUrgency(for: 8) == 0.25)
        #expect(rules.bonusUrgency(for: 14) == 0.25)

        //Entrega em 15+.
        #expect(rules.bonusUrgency(for: 15) == 0.00)
        #expect(rules.bonusUrgency(for: 30) == 0.00)

        //Nenhuma entrega.
        #expect(rules.bonusUrgency(for: nil) == 0.00)
    }
}
