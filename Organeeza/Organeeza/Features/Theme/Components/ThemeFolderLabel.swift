import SwiftUI

/// Representação visual de uma pasta na grade da aba Temas.
///
/// Use `ThemeFolderLabel(title: theme.title, colorKey: theme.colorKey)` como rótulo de
/// `ThemeActionsMenu`. O menu trata os gestos da pasta.
struct ThemeFolderLabel: View {
    let title: String
    let colorKey: String

    var body: some View {
        Image("folderButton")
            .renderingMode(.original)
            .resizable()
            .aspectRatio(166.0 / 137.0, contentMode: .fit)
            .background {
                Image("folderButtonTab")
                    .renderingMode(.template)
                    .resizable()
                    .foregroundStyle(Color(colorKey))
            }
            .overlay(alignment: .bottomLeading) {
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                    .padding(.horizontal, 15)
                    .padding(.bottom, 18)
            }
            .accessibilityLabel(title)
    }
}
