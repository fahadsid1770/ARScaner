import SwiftUI

struct ScanTipsOverlay: View {
    @Binding var isShowing: Bool
    private let tips: [(String, String, String)] = [
        ("light.max", "Good Lighting", "Use bright, even lighting."),
        ("arrow.triangle.2.circlepath", "Move Slowly", "Orbit the object smoothly."),
        ("cube.transparent", "Object Choice", "Textured surfaces scan best."),
        ("ruler", "Distance", "Stay 30-60 cm away."),
        ("hand.raised", "Keep Still", "The object must not move."),
        ("repeat", "Multiple Passes", "Use Add Pass for complete models.")
    ]
    var body: some View {
        ZStack {
            Color.black.opacity(0.88).ignoresSafeArea()
            VStack(spacing: 0) {
                Text("Scanning Tips").font(.title2.bold()).foregroundStyle(.white).padding(.top, 40).padding(.bottom, 24)
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(tips, id: \.1) { icon, title, desc in
                            HStack(alignment: .top, spacing: 14) {
                                Image(systemName: icon).font(.title3).foregroundStyle(.blue).frame(width: 30)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(title).bold().foregroundStyle(.white)
                                    Text(desc).font(.subheadline).foregroundStyle(.white.opacity(0.72))
                                }
                            }.padding().frame(maxWidth: .infinity, alignment: .leading)
                                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.07)))
                        }
                    }.padding(.horizontal)
                }
                Button("Got It!") { isShowing = false }.buttonStyle(PrimaryButtonStyle(color: .blue)).padding(.vertical, 28)
            }
        }
    }
}