import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @EnvironmentObject var library: ScanLibrary
    @State private var showDeleteAllConfirm = false
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(CaptureQuality.allCases, id: \.self) { quality in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(quality.rawValue)
                                Text(quality.subtitle).font(.caption).foregroundStyle(.secondary)
                                Text("Est. \(quality.estimatedTime)").font(.caption2).foregroundStyle(.blue)
                            }
                            Spacer()
                            if settings.captureQuality == quality { Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue) }
                        }.contentShape(Rectangle()).onTapGesture { settings.captureQuality = quality }
                    }
                } header: { Text("Capture Quality") }
                Section("Preferences") {
                    Toggle("Haptic Feedback", isOn: $settings.hapticsEnabled)
                    Toggle("Completion Notifications", isOn: $settings.notificationsEnabled)
                        .onChange(of: settings.notificationsEnabled) { _, newValue in if newValue { requestNotifPermission() } }
                }
                Section("Storage") {
                    HStack { Text("Total Scans"); Spacer(); Text("\(library.scans.count)").foregroundStyle(.secondary) }
                    HStack { Text("Storage Used"); Spacer(); Text(library.totalStorageUsed).foregroundStyle(.secondary) }
                    Button(role: .destructive) { showDeleteAllConfirm = true } label: { Label("Delete All Scans", systemImage: "trash.fill") }
                }
                Section("About") {
                    HStack { Text("Version"); Spacer(); Text("2.0.0").foregroundStyle(.secondary) }
                    HStack { Text("Powered by"); Spacer(); Text("Apple RealityKit").foregroundStyle(.secondary) }
                    HStack { Text("File Format"); Spacer(); Text("USDZ").foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog("Delete All Scans?", isPresented: $showDeleteAllConfirm, titleVisibility: .visible) {
                Button("Delete All", role: .destructive) { library.deleteAllScans() }
            } message: { Text("All \(library.scans.count) scans will be permanently deleted.") }
        }
    }
    private func requestNotifPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            if !granted { Task { @MainActor in settings.notificationsEnabled = false } }
        }
    }
}