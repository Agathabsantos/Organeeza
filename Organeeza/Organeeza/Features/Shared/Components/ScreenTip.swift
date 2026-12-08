//
//  ScreenTip.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 07/12/26.
//

import Foundation

/// Uma dica exibida no popover de ajuda.
struct ScreenTip {
    let icon: String
    let title: String
    let message: String
}

extension ScreenTip {
    static let themeTips: [ScreenTip] = [
        ScreenTip(icon: "folder",
                  title: "O que são temas?",
                  message: "Tudo o que você precisa estudar: matérias da faculdade, apresentações de seminário ou assuntos específicos de uma matéria."),
        ScreenTip(icon: "plus",
                  title: "Crie um tema",
                  message: "Toque no + e informe a dificuldade e as datas das provas para receber uma sugestão de tempo de estudo."),
        ScreenTip(icon: "timer",
                  title: "Estude com o cronômetro",
                  message: "Abra um tema para iniciar o cronômetro. O tempo continua contando mesmo se você sair da tela."),
        ScreenTip(icon: "hand.tap",
                  title: "Excluir um tema",
                  message: "Pressione e segure a pasta do tema para excluí-lo.")
    ]

    static let rhythmTips: [ScreenTip] = [
        ScreenTip(icon: "chart.bar",
                  title: "Resumo da semana",
                  message: "Veja quanto você já estudou em relação ao tempo disponível na semana."),
        ScreenTip(icon: "pencil",
                  title: "Ajuste seu ritmo",
                  message: "Toque no card de resumo para editar seus dias e horas de estudo."),
        ScreenTip(icon: "lightbulb",
                  title: "Sugestão por tema",
                  message: "Cada tema recebe uma parte do seu tempo, de acordo com a dificuldade e as datas das provas."),
        ScreenTip(icon: "line.3.horizontal.decrease",
                  title: "Ordene a lista",
                  message: "Use o filtro para ordenar os temas por prioridade, nome ou data da prova.")
    ]

    /// Dicas da aba Cronômetro, no detalhe do tema.
    static let chronometerTips: [ScreenTip] = [
        ScreenTip(icon: "clock",
                  title: "De onde vem esse tempo?",
                  message: "É a sugestão de estudo para este tema, calculada a partir dos dias e das horas por dia que você informou em Meu Ritmo."),
        ScreenTip(icon: "chart.pie",
                  title: "Por que esse valor?",
                  message: "Seu tempo é dividido entre os temas. Os mais difíceis, priorizados ou com prova mais próxima recebem mais tempo."),
        ScreenTip(icon: "timer",
                  title: "Pode sair da tela",
                  message: "O cronômetro continua contando mesmo se você sair da tela."),
        ScreenTip(icon: "square.and.pencil",
                  title: "Estudou sem o cronômetro?",
                  message: "Use \"Inserir tempo manualmente\" para registrar esse tempo.")
    ]
}
