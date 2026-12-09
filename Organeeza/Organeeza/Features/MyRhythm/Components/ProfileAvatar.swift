//
//  ProfileAvatar.swift
//  Organeeza
//

import SwiftUI

/// Exibe o avatar escolhido para o perfil.
///
/// Use `ProfileAvatar(avatar: user.avatar)` no resumo do perfil. Na edição, acrescente
/// `size: 112, showsPencilBadge: true` para identificar o seletor.
struct ProfileAvatar: View {
    static let outlineColor = Color("LightYellow")

    let avatar: Avatar
    var size: CGFloat = 64
    /// Mostra o selo de câmera (usado na edição).
    var showsPencilBadge = false

    var body: some View {
        Image(avatar.rawValue)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(.circle)
            .overlay(
                Circle()
                    .stroke(Self.outlineColor, lineWidth: showsPencilBadge ? 4 : 0)
            )
            .overlay(alignment: .bottomTrailing) {
                if showsPencilBadge {
                    Image(systemName: "pencil")
                        .font(.system(size: 20))
                        .foregroundStyle(Color("UserIconColor"))
                        .frame(width: 30, height: 30)
                        .background(Color("LightYellow"), in: .circle)
                }
            }
    }
}

#Preview {
    HStack(spacing: 32) {
        ProfileAvatar(avatar: .lightGreen)
        ProfileAvatar(avatar: .lightTerracota, size: 112, showsPencilBadge: true)
    }
    .padding()
}
