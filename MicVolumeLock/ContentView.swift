import SwiftUI

struct ContentView: View {
    @StateObject private var manager = AudioDeviceManager()
    @StateObject private var settings = SettingsStore()

    @State private var showPopup = false
    @State private var selectedForAdd: Set<AudioDevice> = []

    var body: some View {
        TabView {
            // ------------------------
            // MICs Tab
            // ------------------------
            VStack {
                HStack {
                    Text("Monitored Microphones")
                        .font(.headline)
                    Spacer()
                    Button(action: {
                        manager.allDevices = manager.fetchAllInputDevices()
                        showPopup = true
                    }) {
                        Image(systemName: "plus")
                        Text("Add Microphones")
                    }
                }.padding()

                List {
                    ForEach(manager.monitoredDevicesList, id: \.id) { device in
                        HStack {
                            Text(device.name)
                            Spacer()
                            Slider(value: Binding(
                                get: { device.targetVolume },
                                set: { manager.updateTargetVolume(for: device, volume: Float32($0)) }
                            ), in: 0...1)
                            Button(action: {
                                manager.stopMonitoring(device: device)
                            }) {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
            }
            .tabItem {
                Label("Mics", systemImage: "mic")
            }

            // ------------------------
            // Options Tab
            // ------------------------
            VStack(alignment: .leading) {
                Toggle("Start on Boot", isOn: $settings.startOnBoot)
                Toggle("Start Minimized", isOn: $settings.startMinimized)
                Spacer()
            }
            .padding()
            .tabItem {
                Label("Settings", systemImage: "gear")
            }

            // ------------------------
            // Logs Tab
            // ------------------------
            ScrollViewReader { scroll in
                List {
                    ForEach(manager.logs.indices, id: \.self) { idx in
                        Text(manager.logs[idx])
                            .font(.system(size: 12, design: .monospaced))
                            .textSelection(.enabled)
                            .id(idx)
                    }
                }
                .listStyle(.inset)
                .onChange(of: manager.logs.count) { _, _ in
                    if let last = manager.logs.indices.last {
                        withAnimation {
                            scroll.scrollTo(last, anchor: .bottom)
                        }
                    }
                }
            }
            .tabItem {
                Label("Logs", systemImage: "doc.text")
            }
        }
        .sheet(isPresented: $showPopup) {
            AddMicsView(manager: manager, selectedDevices: $selectedForAdd, showPopup: $showPopup)
        }
    }
}
