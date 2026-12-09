//
//  FormTimePicker.swift
//  Organeeza
//

import SwiftUI

/// Campo de tempo que, ao ser tocado, estica e mostra as roletas de horas e minutos.
///
/// Enquanto o usuário gira as roletas, o texto do campo mostra o valor escolhido.
///
/// No cadastro ou na edição do perfil, passe os dois valores editáveis. Cada roleta escreve diretamente
/// no estado da tela.
///
/// ```swift
/// FormTimePicker(label: "Tempo por dia", placeholder: "Selecione o tempo", hours: $hours, minutes: $minutes)
/// ```
struct FormTimePicker: View {
    let label: String
    let placeholder: String
    @Binding var hours: Int
    @Binding var minutes: Int
    @Environment(\.formStyle) private var formStyle

    /// O campo está aberto (mostrando as roletas)?
    @State private var isExpanded = false

    /// Ainda não escolheu nenhum tempo?
    private var isEmpty: Bool {
        hours == 0 && minutes == 0
    }

    /// Texto do campo: o valor escolhido ou o placeholder.
    private var valueText: String {
        isEmpty ? placeholder : "\(hours)h \(minutes)min"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color("LabelColor"))

            VStack(spacing: 0) {
                // Linha do campo: toca para abrir ou fechar
                Button {
                    withAnimation(.snappy) {
                        isExpanded.toggle()
                    }
                } label: {
                    HStack {
                        Text(valueText)
                            .font(.callout)
                            .foregroundStyle(Color(isEmpty ? "PlaceholderColor" : "LabelColor"))
                            .contentTransition(.numericText())
                            .animation(.snappy, value: valueText)

                        Spacer()

                        Image(systemName: "chevron.down")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color("PlaceholderColor"))
                            .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    }
                    .padding(.horizontal, 16)
                    // Aberto: menos espaço embaixo do texto, para colar nas roletas
                    .padding(.top, isExpanded ? 10 : 0)
                    .padding(.bottom, isExpanded ? 2 : 0)
                    .frame(height: isExpanded ? nil : 40)
                    .contentShape(.rect)
                }

                // Roletas (só aparecem com o campo aberto)
                if isExpanded {
                    HStack(spacing: 0) {
                        Picker("Horas", selection: $hours) {
                            ForEach(0..<24) { hour in
                                Text("\(hour) h")
                                    .font(.system(size: 17))
                                    .foregroundStyle(Color("LabelColor"))
                            }
                        }

                        Picker("Minutos", selection: $minutes) {
                            // De 5 em 5 minutos: 0, 5, 10... 55
                            ForEach(Array(stride(from: 0, to: 60, by: 5)), id: \.self) { minute in
                                Text("\(minute) min")
                                    .font(.system(size: 17))
                                    .foregroundStyle(Color("LabelColor"))
                            }
                        }
                    }
                    .pickerStyle(.wheel)
                    // Altura da roleta: o espaço acima do valor escolhido
                    // é (altura - 34) / 2. Com 72, sobram só uns 19 pontos.
                    .frame(height: 72)
                    .clipped()
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .background(formStyle.fieldColor)
            .clipShape(.rect(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(formStyle.borderColor, lineWidth: 1)
            )
        }
    }
}

#Preview {
    VStack {
        FormTimePicker(
            label: "Qual seu tempo disponível por dia?",
            placeholder: "Selecione o tempo",
            hours: .constant(0),
            minutes: .constant(0)
        )
        .padding()

        Spacer()
    }
    .background(Color("BackgroundColorView"))
}
