import SwiftUI

/// Seletor de avatar da edição de perfil. Ao tocar na imagem atual, a pessoa pode escolher outra na
/// grade.
///
/// Em `EditProfileSheet`, use `AvatarPicker(selectedAvatar: $viewModel.selectedAvatar)`. A seleção
/// altera o rascunho que o formulário salvará.
struct AvatarPicker: View {
    @Binding var selectedAvatar: Avatar
    @State private var isChoosingAvatar = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.snappy) {
                    isChoosingAvatar.toggle()
                }
            } label: {
                ProfileAvatar(avatar: selectedAvatar, size: 112, showsPencilBadge: true)
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
            .zIndex(1)

            if isChoosingAvatar {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                    ForEach(Avatar.allCases, id: \.self) { avatar in
                        Button {
                            selectedAvatar = avatar
                        } label: {
                            ProfileAvatar(avatar: avatar, size: 56)
                                .overlay {
                                    if avatar == selectedAvatar {
                                        Circle().strokeBorder(ProfileAvatar.outlineColor, lineWidth: 3)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
                .background(FormStyle.sheet.fieldColor)
                .clipShape(.rect(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(FormStyle.sheet.borderColor, lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .padding(.top, 12)
                .transition(.scale(scale: 0.01, anchor: .top).combined(with: .opacity))
            }
        }
    }
}
