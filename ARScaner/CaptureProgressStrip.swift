import SwiftUI

struct CaptureProgressStrip: View {
    let capturedFrames: Int
    private var filled: Int { min(capturedFrames / 4, 12) }
    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<12, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2).fill(i < filled ? Color.green : Color.white.opacity(0.25)).frame(width: 20, height: 7)
            }
        }.animation(.easeInOut, value: capturedFrames)
    }
}