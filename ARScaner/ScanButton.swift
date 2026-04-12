import SwiftUI

struct ScanButton: View {
    let label: String
    let color: Color
    let action: () -> Void
    var body: some View { Button(label, action: action).buttonStyle(PrimaryButtonStyle(color: color)) }
}