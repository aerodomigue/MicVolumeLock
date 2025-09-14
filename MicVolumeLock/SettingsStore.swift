import SwiftUI

class SettingsStore: ObservableObject {
    @Published var startOnBoot: Bool {
        didSet { AppSettings.startOnBoot = startOnBoot }
    }
    
    @Published var startMinimized: Bool {
        didSet { AppSettings.startMinimized = startMinimized }
    }
    
    init() {
        self.startOnBoot = AppSettings.startOnBoot
        self.startMinimized = AppSettings.startMinimized
    }
}
