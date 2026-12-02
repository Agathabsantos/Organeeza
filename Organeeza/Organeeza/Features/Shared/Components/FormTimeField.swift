//
//  FormTimeField.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 30/11/26.
//

import SwiftUI

/// Campo de tempo que abre uma sheet com a roleta de horas e minutos.
struct FormTimeField: View {
    let label: String
    let placeholder: String
    @Binding var hours: Int
    @Binding var minutes: Int
    @Environment(\.dismiss) private var dismiss

    // Valores temporários: só são salvos ao tocar no check
    @State private var tempHours = 0
    @State private var tempMinutes = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Cabeçalho: X, título e check
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(Color("LabelColor"))
                        .frame(width: 44, height: 44)
                        .background(Color("TextFieldColorView"), in: .circle)
                }

                Spacer()

                Text("Tempo disponível")
                    .font(.headline)
                    .foregroundStyle(Color("LabelColor"))

                Spacer()

                Button {
                    hours = tempHours
                    minutes = tempMinutes
                    dismiss()
                } label: {
                    Image(systemName: "checkmark")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color("ButtonColor"), in: .circle)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            
            // Roletas
            HStack(spacing: 0) {
                Picker("Horas", selection: $tempHours) {
                    ForEach(0..<41) { hour in
                        Text("\(hour)h").tag(hour)
                    }
                }
                Picker("Minutos", selection: $tempMinutes) {
                    ForEach(0..<60) { minute in
                        Text("\(minute) min").tag(minute)
                    }
                }
            }
            .pickerStyle(.wheel)
            .padding(.horizontal, 24)
        }
        .onAppear {
            tempHours = hours
            tempMinutes = minutes
        }
    }
}


#Preview {
    VStack {
        FormTimeField(
            label: "Qual seu tempo disponível nesse intervalo?",
            placeholder: "Selecione o tempo",
            hours: .constant(0),
            minutes: .constant(0)
        )
        .padding()
    }
    .background(Color("BackgroundColorView"))
}
