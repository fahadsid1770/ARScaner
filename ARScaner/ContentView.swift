import SwiftUI

public struct ContentView: View {
    public var body: some View {
        TabView {
            ScannerView()
                .tabItem { Label("Scanner", systemImage: "camera.viewfinder") }
            GalleryView()
                .tabItem { Label("Files", systemImage: "folder") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gear") }
        }
    }
}