//
//  RhythmSummaryCard.swift
//  Organeeza
//

import SwiftUI

/// Card amarelo do topo do Meu Ritmo: saudação e progresso da semana.
struct RhythmSummaryCard: View {
    let userName: String
    let avatar: Avatar
    let days: Int
    let studiedText: String   // ex.: "3h40"
    let goalText: String      // ex.: "de 10h"
    let progress: Double      // de 0 a 1
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Saudação
            HStack(spacing: 16) {
                ProfileAvatar(avatar: avatar, size: 64)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Olá, \(userName)!")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Color("TitleCard"))
                    Text("confira como você está indo")
                        .font(.system(size: 15))
                        .foregroundStyle(Color("SubtitleCards"))
                }
            }

            // Ritmo da semana
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("Seu ritmo em")
                        .font(.system(size: 19, weight: .semibold))
                    Text("\(days) dias")
                        .font(.system(size: 17))
                }
                .foregroundStyle(Color("TitleCard"))

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(studiedText)
                        .font(.system(size: 40, weight: .bold))
                    Text(goalText)
                        .font(.system(size: 22, weight: .semibold))
                }
                .foregroundStyle(Color("TitleCard"))

                ProgressBar(progress: progress, height: 10)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Favos de mel decorativos
        .background(alignment: .topTrailing) {
            ZStack(alignment: .topTrailing) {
                Hexagon()
                    .fill(Color("MyRhythmVCardHoneyCombCellColor"))
                    .frame(width: 150, height: 130)
                    .offset(x: 50, y: -20)
                Hexagon()
                    .fill(Color("MyRhythmVCardHoneyCombCellColor"))
                    .frame(width: 56, height: 48)
                    .offset(x: -40, y: 125)
                Hexagon()
                    .fill(Color("MyRhythmVCardHoneyCombCellColor"))
                    .frame(width: 56, height: 48)
                    .offset(x: 12, y: 115)
            }
        }
        .background(Color("MyRhythmVCardBackground"))
        .clipShape(.rect(cornerRadius: 32))
        // Botão de editar
        .overlay(alignment: .topTrailing) {
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Color("CardButtonIconColor"))
                    .frame(width: 36, height: 36)
                    .background(Color("LightTerracota"), in: .circle)
            }
            .accessibilityLabel("Editar meu ritmo")
            .padding(18)
        }
    }
}

#Preview {
    RhythmSummaryCard(
        userName: "Usuário",
        avatar: .lightTerracota,
        days: 16,
        studiedText: "3h40",
        goalText: "de 10h",
        progress: 0.8
    ) { }
    .padding()
    .background(Color("BackgroundColorView"))
}
