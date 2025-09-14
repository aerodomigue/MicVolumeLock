import Foundation
import LaunchAtLogin

struct AppSettings {
    private static let monitoredDevicesKey = "monitoredDevices"
    private static let deviceVolumesKey = "deviceVolumes"
    private static let startOnBootKey = "startOnBoot"
    private static let startMinimizedKey = "startMinimized"

    // --------------------
    // Monitored devices
    // --------------------
    static func save(monitoredDevices: [AudioDevice]) {
        let ids = monitoredDevices.map { $0.id }
        let volumes = monitoredDevices.reduce(into: [String: Float32]()) { dict, device in
            dict[String(device.id)] = device.targetVolume
        }

        UserDefaults.standard.set(ids, forKey: monitoredDevicesKey)
        UserDefaults.standard.set(volumes, forKey: deviceVolumesKey)
    }

    static func load(allDevices: [AudioDevice]) -> [AudioDevice] {
        guard let savedIDs = UserDefaults.standard.array(forKey: monitoredDevicesKey) as? [UInt32],
              let savedVolumes = UserDefaults.standard.dictionary(forKey: deviceVolumesKey) as? [String: Float32] else {
            return []
        }

        return allDevices.compactMap { device in
            if savedIDs.contains(device.id) {
                if let volume = savedVolumes[String(device.id)] {
                    device.updateTargetVolume(volume)
                }
                return device
            }
            return nil
        }
    }

    // --------------------
    // Start on boot
    // --------------------
    static var startOnBoot: Bool {
        get { UserDefaults.standard.bool(forKey: startOnBootKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: startOnBootKey)
            LaunchAtLogin.isEnabled = newValue
        }
    }

    // --------------------
    // Start minimized
    // --------------------
    static var startMinimized: Bool {
        get { UserDefaults.standard.bool(forKey: startMinimizedKey) }
        set { UserDefaults.standard.set(newValue, forKey: startMinimizedKey) }
    }
}
