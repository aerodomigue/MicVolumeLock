import Foundation
import CoreAudio

class AudioDevice: Hashable {
    public let id: AudioDeviceID
    public let name: String
    private(set) var targetVolume: Float32

    init(id: AudioDeviceID, targetVolume: Float32 = 1.0) {
        self.id = id
        self.name = AudioDevice.fetchDeviceName(id: id)
        self.targetVolume = targetVolume
    }

    func updateTargetVolume(_ volume: Float32) {
        self.targetVolume = volume
    }
    
    // MARK: - Hashable & Equatable
    static func == (lhs: AudioDevice, rhs: AudioDevice) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    private static func fetchDeviceName(id: AudioDeviceID) -> String {
        var addr = AudioObjectPropertyAddress(
            mSelector: kAudioObjectPropertyName,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var cfName: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        let status = AudioObjectGetPropertyData(id, &addr, 0, nil, &size, &cfName)
        if status != noErr { return "Unknown Device (\(id))" }
        return cfName?.takeRetainedValue() as String? ?? "Unknown Device (\(id))"
    }
}
