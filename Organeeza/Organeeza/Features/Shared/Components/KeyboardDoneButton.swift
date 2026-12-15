import SwiftUI

/// Botão da barra inferior que encerra a edição dos dias no cadastro e no perfil.
struct KeyboardDoneButton: View {
    @Environment(\.colorScheme) private var colorScheme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Concluir")
                .foregroundStyle(colorScheme == .dark ? Color(.black) : Color("ButtonTextColor"))
        }
        .buttonStyle(.glassProminent)
        .controlSize(.regular)
        .tint(Color("ButtonColor"))
        .padding(.trailing, 14)
        .padding(.bottom, 8)
    }
}
