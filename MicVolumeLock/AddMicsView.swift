import SwiftUI

struct AddMicsView: View {
    @ObservedObject var manager: AudioDeviceManager
    @Binding var selectedDevices: Set<AudioDevice>
    @Binding var showPopup: Bool

    var body: some View {
        VStack {
            Text("Select Microphones to Monitor")
                .font(.headline)
                .padding()

            List(manager.allDevices, id: \.id) { device in
                HStack {
                    Text(device.name)
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { selectedDevices.contains(device) },
                        set: { isSelected in
                            if isSelected {
                                selectedDevices.insert(device)
                            } else {
                                selectedDevices.remove(device)
                            }
                        }
                    ))
                    .toggleStyle(.checkbox)
                }
            }

            HStack {
                Button("Cancel") { showPopup = false }
                Spacer()
                Button("Add") {
                    manager.startMonitoring(forDevices: Array(selectedDevices))
                    showPopup = false
                    selectedDevices.removeAll()
                }
            }
            .padding()
        }
        .frame(width: 400, height: 400)
    }
}
