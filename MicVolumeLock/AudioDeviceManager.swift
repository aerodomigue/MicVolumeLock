import Foundation
import CoreAudio
import Combine

class AudioDeviceManager: ObservableObject {

    @Published var logs: [String] = []
    @Published private(set) var monitoredDevices: [AudioDevice] = []
    @Published var allDevices: [AudioDevice] = []

    // Pour limiter les logs
    private var lastLog: [AudioDeviceID: (time: Date, volume: Float32)] = [:]

    // Pour stocker l'association deviceID -> AudioObjectPropertyAddress (utile pour stop)
    private var deviceAddresses: [AudioDeviceID: AudioObjectPropertyAddress] = [:]

    init() {
        self.allDevices = fetchAllInputDevices()
        loadSettings() // charge les devices et volumes sauvegardés au lancement
    }

    var monitoredDevicesList: [AudioDevice] {
        monitoredDevices
    }
    
    
    // MARK: - Fetch devices

    func fetchAllInputDevices() -> [AudioDevice] {
        var devices: [AudioDevice] = []

        var propertySize: UInt32 = 0
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var status = AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject),
                                                    &address, 0, nil, &propertySize)
        if status != noErr {
            log("❌ Error getting devices size: \(status)")
            return []
        }

        let deviceCount = Int(propertySize) / MemoryLayout<AudioDeviceID>.size
        var deviceIDs = [AudioDeviceID](repeating: 0, count: deviceCount)
        status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject),
                                            &address, 0, nil, &propertySize, &deviceIDs)
        if status != noErr {
            log("❌ Error getting device IDs: \(status)")
            return []
        }

        // Filter input devices only
        for id in deviceIDs {
            var size = UInt32(MemoryLayout<UInt32>.size)
            var inputAddr = AudioObjectPropertyAddress(
                mSelector: kAudioDevicePropertyStreams,
                mScope: kAudioDevicePropertyScopeInput,
                mElement: kAudioObjectPropertyElementMain
            )
            let status = AudioObjectGetPropertyDataSize(id, &inputAddr, 0, nil, &size)
            if status == noErr && size > 0 {
                devices.append(AudioDevice(id: id))
            }
        }

        return devices
    }

    // MARK: - Monitoring
    
    func updateTargetVolume(for device: AudioDevice, volume: Float32) {
        device.updateTargetVolume(volume)       // Met à jour la valeur cible
        if isMonitoring(device: device) {
            setInputVolumeToTarget(device: device)  // Force immédiatement le volume
        }
        saveSettings() // <-- sauvegarde après ajout
    }

    func startMonitoring(forDevices devices: [AudioDevice]) {
        for device in devices {
            startMonitoring(device: device)
        }
    }

    func startMonitoring(device: AudioDevice) {
        guard !monitoredDevices.contains(where: { $0.id == device.id }) else { return }

        monitoredDevices.append(device)
        addVolumeListener(device: device)
        setInputVolumeToTarget(device: device) // initial force
        log("✅ Monitoring started for device id: \(device.id) | name: \(device.name)")
        saveSettings() // <-- sauvegarde après ajout
    }

    func stopMonitoring(device: AudioDevice) {
        if let index = monitoredDevices.firstIndex(where: { $0.id == device.id }) {
            monitoredDevices.remove(at: index)
            removeVolumeListener(device: device)
            log("❌ Monitoring stopped for device id: \(device.id) | name: \(device.name)")
            saveSettings() // <-- sauvegarde après ajout
        }
    }

    func stopAllMonitoring() {
        for device in monitoredDevices {
            removeVolumeListener(device: device)
        }
        monitoredDevices.removeAll()
    }

    func isMonitoring(device: AudioDevice) -> Bool {
        monitoredDevices.contains(where: { $0.id == device.id })
    }

    // MARK: - Volume

    func setInputVolumeToTarget(device: AudioDevice) {
        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioObjectPropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )

        var currentVolume: Float32 = 0
        var size = UInt32(MemoryLayout<Float32>.size)
        let statusRead = AudioObjectGetPropertyData(device.id, &addr, 0, nil, &size, &currentVolume)
        if statusRead != noErr { return }

        if abs(currentVolume - device.targetVolume) > 0.001 {
            var newVolume: Float32 = device.targetVolume
            let statusSet = AudioObjectSetPropertyData(device.id, &addr, 0, nil,
                                                       UInt32(MemoryLayout<Float32>.size), &newVolume)
            if statusSet != noErr {
                log("❌ Failed to set volume (status \(statusSet)) for device id: \(device.id)")
                return
            }

            let now = Date()
            if let last = lastLog[device.id], now.timeIntervalSince(last.time) < 1.0 &&
                abs(last.volume - newVolume) < 0.001 {
                return
            }

            lastLog[device.id] = (time: now, volume: newVolume)
            log("🔒 Volume reset to \(newVolume*100)% for device id: \(device.id) | name: \(device.name)")
        }
    }

    // MARK: - Listeners using C-style callback

    private func addVolumeListener(device: AudioDevice) {
        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyVolumeScalar,
            mScope: kAudioObjectPropertyScopeInput,
            mElement: kAudioObjectPropertyElementMain
        )

        // Stocker une copie mutable
        deviceAddresses[device.id] = addr

        let unmanaged = Unmanaged.passUnretained(self).toOpaque()
        let status = AudioObjectAddPropertyListener(device.id, &addr, volumeCallback, unmanaged)
        if status != noErr {
            log("❌ Failed to add listener for device id: \(device.id) | name: \(device.name)")
        } else {
            log("🔔 Listener added for device id: \(device.id) | name: \(device.name)")
        }
    }

    private func removeVolumeListener(device: AudioDevice) {
        guard var addr = deviceAddresses[device.id] else { return } // <-- var ici
        let unmanaged = Unmanaged.passUnretained(self).toOpaque()
        AudioObjectRemovePropertyListener(device.id, &addr, volumeCallback, unmanaged)
        deviceAddresses[device.id] = nil
    }


    private let volumeCallback: AudioObjectPropertyListenerProc = { (deviceID, numberAddresses, addresses, userData) -> OSStatus in
        let manager = Unmanaged<AudioDeviceManager>.fromOpaque(userData!).takeUnretainedValue()
        if let device = manager.monitoredDevices.first(where: { $0.id == deviceID }) {
            manager.setInputVolumeToTarget(device: device)
        }
        return noErr
    }
    
    // MARK: - Save/Load
    
    func saveSettings() {
        AppSettings.save(monitoredDevices: monitoredDevices)
    }

    func loadSettings() {
        monitoredDevices = AppSettings.load(allDevices: allDevices)
        // Ajouter les listeners pour les devices chargés
        for device in monitoredDevices {
            addVolumeListener(device: device)
        }
    }

    // MARK: - Logging

    private func log(_ message: String) {
        DispatchQueue.main.async {
            self.logs.append("[\(Date())] \(message)")
            if self.logs.count > 1000 {
                self.logs.removeFirst()
            }
        }
    }
}
