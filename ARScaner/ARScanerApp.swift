import SwiftUI
import UserNotifications

@main struct ARScanerApp: SwiftUI.App {
    @StateObject private var library = ScanLibrary()
    @StateObject private var settings = AppSettings()

    var body: some SwiftUI.Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .environmentObject(settings)
                .onAppear {
                    library.load()
                    settings.load()
                    requestNotificationPermission()
                }
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }
}