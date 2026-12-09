//
//  ThemeView.swift
//  Organeeza
//
//  Created by Pedro Canute on 27/11/26.
//

import SwiftUI
import SwiftData

/// Tela inicial da aba Temas, com a lista de temas do usuário.
///
/// A raiz da aba usa `ThemeView(themeViewModel: ThemeViewModel(repository: repository))` e fornece o
/// coordenador no ambiente. A grade observa os temas do SwiftData.
struct ThemeView: View {
    let themeViewModel: ThemeViewModel
    @Query private var themes: [Theme]
    @Environment(Coordinator.self) private var coordinator

    @State private var themeToDelete: Theme?
    @State private var showsDeleteError = false
    @State private var showsTips = false
    @ScaledMetric(relativeTo: .footnote) private var minimumFolderWidth: CGFloat = 130
    @ScaledMetric(relativeTo: .footnote) private var maximumFolderWidth: CGFloat = 166

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    // Linha 1: título + botões
                    HStack {
                        Text("Temas")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(Color("ViewTitleColor"))
                       
                        Spacer()

                        // Botões na mesma cápsula de vidro
                        HStack(spacing: 20) {
                            Button("Dicas", systemImage: "questionmark.circle") {
                                showsTips = true
                            }
                            .popover(isPresented: $showsTips, attachmentAnchor: .point(.bottom), arrowEdge: .top) {
                                TipsPopover(tips: ScreenTip.themeTips)
                            }
                            
                            Button("Novo tema", systemImage: "plus") {
                                coordinator.present(.newTheme)
                            }
                        }
                        .labelStyle(.iconOnly)
                        .font(.title3)
                        .foregroundStyle(Color("LabelColor"))
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .glassEffect(.regular.interactive(), in: .capsule)
                    }

                    // Linha 2: subtítulo com a largura toda
                    Text("Veja os temas que compõem sua rotina.")
                        .font(.subheadline)
                        .foregroundStyle(Color("ViewSubtitleColor"))
                        .lineLimit(1)
                        .padding(.top, 2)
                }

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: minimumFolderWidth, maximum: maximumFolderWidth), spacing: 12)],
                    alignment: .leading,
                    spacing: 16
                ) {
                    ForEach(themes) { theme in
                        ThemeActionsMenu(theme: theme, coordinator: coordinator) {
                            showsDeleteError = false
                            themeToDelete = theme
                        } label: {
                            ThemeFolderLabel(title: theme.title, colorKey: theme.colorKey)
                        }
                    }
                }
                
                if showsDeleteError {
                    Text("Não foi possível excluir o tema.")
                        .foregroundStyle(.red)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 18)
        }
        // Aviso centralizado na tela quando não há temas
        .overlay {
            if themes.isEmpty {
                EmptyStateView(
                    title: "Nenhum tema ainda",
                    message: "Toque no + para adicionar seu primeiro tema e começar a organizar seus estudos."
                )
                .padding(.horizontal, 24)
            }
        }
        .background {
            HoneycombBackground()
        }
        .toolbar(.hidden, for: .navigationBar)
        .alert(item: $themeToDelete) { theme in
            Alert(title: Text("Excluir \(theme.title)?"),
                message: Text("As avaliações e as sessões de estudo deste tema também serão excluídas."),
                primaryButton: .destructive(Text("Excluir")) {
                    do {
                        try themeViewModel.delete(theme: theme)
                    } catch {
                        showsDeleteError = true
                    }
                },
                secondaryButton: .cancel(Text("Cancelar"))
            )
        }
    }
}

#Preview {
    ThemeCoordinatorView()
        .modelContainer(for: Theme.self, inMemory: true)
}
