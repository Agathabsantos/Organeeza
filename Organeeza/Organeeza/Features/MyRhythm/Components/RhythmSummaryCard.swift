//
//  RhythmSummaryCard.swift
//  Organeeza
//

import SwiftUI

/// Card de perfil do Meu Ritmo. Mostra o tempo estudado em relação à meta do plano e oferece acesso à
/// edição do perfil.
///
/// A tela fornece os textos já formatados, inclusive o excedente, e abre a edição no toque do lápis.
///
/// ```swift
/// RhythmSummaryCard(
///     userName: "Ana", avatar: .lightGreen, days: 3,
///     studiedText: "2h", goalText: "de 6h", progress: 1.0 / 3
/// ) { isShowingEditProfile = true }
/// ```
struct RhythmSummaryCard: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .largeTitle) private var timeFontSize: CGFloat = 40

    let userName: String
    let avatar: Avatar
    let days: Int
    let studiedText: String   // ex.: "3h40"
    let goalText: String      // ex.: "de 10h"
    let progress: Double      // de 0 a 1
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 12) {
                    ProfileAvatar(avatar: avatar, size: 64)
                    if !dynamicTypeSize.isAccessibilitySize {
                        greeting
                    }
                    Spacer(minLength: 0)
                    Button(action: onEdit) {
                        Image(systemName: "pencil")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(9)
                            .background(Color("LightTerracota"), in: .circle)
                    }
                    .accessibilityLabel("Editar meu ritmo")
                }
                if dynamicTypeSize.isAccessibilitySize {
                    greeting
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("**Ritmo de estudo:** \(days) dias")
                    .font(.body)
                    .foregroundStyle(Color("TitleCard"))

                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        timeLabels
                    }
                    .fixedSize()
                    VStack(alignment: .leading, spacing: 2) {
                        timeLabels
                    }
                    .fixedSize(horizontal: false, vertical: true)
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
    }

    private var greeting: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Olá, \(userName)!")
                .font(.title2.weight(.semibold))
                .foregroundStyle(Color("TitleCard"))
            Text("confira como você está indo")
                .font(.subheadline)
                .foregroundStyle(Color("SubtitleCards"))
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var timeLabels: some View {
        Text(studiedText)
            .font(.system(size: timeFontSize, weight: .bold))
        Text(goalText)
            .font(.title2.weight(.semibold))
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
