import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding().frame(minWidth: 160).background(.ultraThinMaterial)
            .foregroundStyle(color)
            .clipShape(RoundedRectangle(cornerRadius: 14)).scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
    }
}