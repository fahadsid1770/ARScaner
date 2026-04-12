import SwiftUI

struct NamePromptSheet: View {
    @Binding var name: String
    var onSave: () -> Void
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "cube.fill").font(.system(size: 64)).foregroundStyle(.blue).padding(.top, 32)
                Text("Model Ready!").font(.title.bold())
                Text("Give your scan a name.").foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 32)
                TextField("e.g. Coffee Mug...", text: $name).textFieldStyle(RoundedBorderTextFieldStyle()).padding(.horizontal, 24).submitLabel(.done).onSubmit { onSave() }
                Button("Save to Gallery", action: onSave).buttonStyle(PrimaryButtonStyle(color: .blue))
                Spacer()
            }.navigationTitle("Name Your Scan").navigationBarTitleDisplayMode(.inline)
        }
    }
}