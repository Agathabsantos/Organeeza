//
//  FormExamsCard.swift
//  Organeeza
//
//  Created by Agatha Barbosa Marinho dos Santos on 02/12/26.
//


import SwiftUI

/// Avaliação ou demanda sendo preenchida no formulário (ainda não salva).
struct ExamDraft: Identifiable {
    let id = UUID()
    var name = ""
    var date = Date()
}

/// Card com o toggle "Possui avaliações ou demandas" e a lista de avaliações.
struct FormExamsCard: View {
    @Binding var hasExams: Bool
    @Binding var exams: [ExamDraft]
    @Environment(\.formStyle) private var formStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Toggle
            Toggle("Possui avaliações ou demandas", isOn: $hasExams)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color("LabelColor"))
                .tint(Color("ToggleActiveColor"))

            // Lista (só aparece com o toggle ligado)
            if hasExams {
                ForEach($exams) { $exam in
                    HStack {
                        TextField(
                            "",
                            text: $exam.name,
                            prompt: Text("Insira o nome")
                                .foregroundStyle(Color("InsertAvaliationPlaceholder"))
                                .font(.callout)
                                .fontWeight(.medium)
                        )
                        .foregroundStyle(Color("AvaliationTextColor"))
                        .font(.callout)
                        .fontWeight(.semibold)
                        

                        DatePicker("Data", selection: $exam.date, displayedComponents: .date)
                            .labelsHidden()
                            .tint(Color("DatePickerColor"))
                    }
                }

                // Adicionar nova avaliação
                Button {
                    exams.append(ExamDraft())
                } label: {
                    Label("Adicionar avaliação ou demanda", systemImage: "plus")
                        .font(.callout)
                        .foregroundStyle(Color("ButtonColor"))
                        .fontWeight(.medium)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, hasExams ? 16 : 0)
        .frame(minHeight: 40)
        .background(formStyle.fieldColor)
        .clipShape(.rect(cornerRadius: hasExams ? 20 : 20))
        .overlay(
            RoundedRectangle(cornerRadius: hasExams ? 20 : 20)
                .stroke(formStyle.borderColor, lineWidth: 1)
        )
        .animation(.default, value: hasExams)
    }
}

#Preview {
    VStack {
        FormExamsCard(
            hasExams: .constant(true),
            exams: .constant([ExamDraft(name: "Avaliação 1"), ExamDraft()])
        )
        .padding()
    }
    .background(Color("BackgroundColorView"))
}
