//
//  ProfileAvatar.swift
//  Organeeza
//

import SwiftUI

/// Foto de perfil do usuário (por enquanto, ícone de pessoa).
struct ProfileAvatar: View {
    var size: CGFloat = 64
    /// Mostra o selo de câmera (usado na edição).
    var showsCameraBadge = false

    var body: some View {
        Image(systemName: "person.fill")
            .font(.system(size: size * 0.45))
            .foregroundStyle(Color("UserIconColor"))
            .frame(width: size, height: size)
            .background(Color("LightTerracota"), in: .circle)
            .overlay(
                Circle()
                    .stroke(Color("LightYellow"), lineWidth: showsCameraBadge ? 4 : 0)
            )
            .overlay(alignment: .bottomTrailing) {
                if showsCameraBadge {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color("UserIconColor"))
                        .frame(width: 30, height: 30)
                        .background(Color("LightYellow"), in: .circle)
                }
            }
    }
}

#Preview {
    HStack(spacing: 32) {
        ProfileAvatar()
        ProfileAvatar(size: 112, showsCameraBadge: true)
    }
    .padding()
}
