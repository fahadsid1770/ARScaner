import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding().frame(minWidth: 160).background(color).foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14)).scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}