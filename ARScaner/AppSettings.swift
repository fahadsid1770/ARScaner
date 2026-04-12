import SwiftUI
import Combine
import Foundation
import RealityKit
import UserNotifications

class AppSettings: ObservableObject {
    @Published var captureQuality: CaptureQuality = .balanced
    @Published var notificationsEnabled: Bool = true
    @Published var hapticsEnabled: Bool = true



    private let captureQualityKey = "settings_captureQuality"
    private let notificationsEnabledKey = "settings_notificationsEnabled"
    private let hapticsEnabledKey = "settings_hapticsEnabled"

    func load() {
        if let raw = UserDefaults.standard.string(forKey: captureQualityKey), let q = CaptureQuality(rawValue: raw) {
            captureQuality = q
        }
        if UserDefaults.standard.object(forKey: notificationsEnabledKey) != nil {
            notificationsEnabled = UserDefaults.standard.bool(forKey: notificationsEnabledKey)
        }
        if UserDefaults.standard.object(forKey: hapticsEnabledKey) != nil {
            hapticsEnabled = UserDefaults.standard.bool(forKey: hapticsEnabledKey)
        }
    }

    func save() {
        UserDefaults.standard.set(captureQuality.rawValue, forKey: captureQualityKey)
        UserDefaults.standard.set(notificationsEnabled, forKey: notificationsEnabledKey)
        UserDefaults.standard.set(hapticsEnabled, forKey: hapticsEnabledKey)
    }
}