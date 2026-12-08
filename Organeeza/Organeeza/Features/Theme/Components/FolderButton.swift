import SwiftUI

struct FolderButton: View {
    let title: String
    let colorKey: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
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
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}
