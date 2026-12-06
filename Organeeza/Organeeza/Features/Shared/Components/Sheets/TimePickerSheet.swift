//
//  TimePickerSheet.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//

import SwiftUI

/// Mini sheet para escolher um tempo em horas e minutos.
///
/// Usada em "Tempo disponível" (boas-vindas) e "Inserir tempo manualmente" (cronômetro).
struct TimePickerSheet: View {
    let title: String
    @Binding var hours: Int
    @Binding var minutes: Int
    
    var onConfirm: ((TimeInterval) throws -> Void)? = nil
    @State private var showsSaveError = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            // Roletas de horas e minutos
            HStack {
                Picker("Horas", selection: $hours) {
                    ForEach(0..<41) { hour in
                        Text("\(hour)h")
                            .foregroundStyle(Color("LabelColor"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(
                                hour == hours ? Color("TextFieldColorView") : .clear,
                                in: .capsule
                            )
                    }
                }

                Picker("Minutos", selection: $minutes) {
                    ForEach(0..<60) { minute in
                        Text("\(minute) min")
                            .foregroundStyle(Color("LabelColor"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(
                                minute == minutes ? Color("TextFieldColorView") : .clear,
                                in: .capsule
                            )
                    }
                }
            }
            .pickerStyle(.wheel)
            .pickerStyle(.wheel)
            .padding(.horizontal, 16)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Fechar (X em vidro)
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) {
                        dismiss()
                    }
                    .tint(.primary)
                }

                // Confirmar (check em vidro preenchido)
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        let seconds = TimeInterval((hours * 60 + minutes) * 60)

                        do {
                            try onConfirm?(seconds)
                            dismiss()
                        } catch {
                            showsSaveError = true
                        }
                    }
                    .disabled(onConfirm != nil && hours == 0 && minutes == 0)
                    .tint(Color("ButtonColor"))
                }
            }
        }
        .alert("Não foi possível registrar o tempo.", isPresented: $showsSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Tente confirmar novamente.")
        }
        .presentationDetents([.height(280)])
        .presentationBackground(Color("BackgroundColorView"))
    }
}

#Preview {
    Text("Tela de fundo")
        .sheet(isPresented: .constant(true)) {
            TimePickerSheet(title: "Tempo disponível", hours: .constant(0), minutes: .constant(0))
        }
}
