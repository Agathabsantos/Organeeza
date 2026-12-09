import SwiftUI

/// Componente compartilhado pelas pastas de Temas e pelos cards de Meu Ritmo. Um toque abre o tema e um
/// toque prolongado apresenta o menu.
///
/// Passe o coordenador da aba e use a ação de exclusão para pedir confirmação na tela que contém o card.
///
/// ```swift
/// ThemeActionsMenu(theme: theme, coordinator: coordinator) {
///     themeToDelete = theme
/// } label: {
///     ThemeFolderLabel(title: theme.title, colorKey: theme.colorKey)
/// }
/// ```
struct ThemeActionsMenu<Label: View>: View {
    let theme: Theme
    let coordinator: Coordinator
    let onDelete: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        Menu {
            Button("Abrir tema", systemImage: "folder") {
                coordinator.push(.themeDetail(theme))
            }
            Button("Editar", systemImage: "pencil") {
                coordinator.present(.editTheme(theme))
            }
            Button("Excluir", systemImage: "trash", role: .destructive, action: onDelete)
        } label: {
            label().contentShape(Rectangle())
        } primaryAction: {
            coordinator.push(.themeDetail(theme))
        }
        .buttonStyle(.plain)
    }
}
