import SwiftUI
import AppKit

@main
struct MicVolumeLockApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView() // pas de fenêtre settings séparée
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Ne pas afficher l'icône Dock
        NSApp.setActivationPolicy(.accessory)

        // 1️⃣ Création de la fenêtre principale
        let contentView = ContentView()
            .frame(width: 500, height: 300)

        window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 300),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.center()
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: contentView)
        window.minSize = NSSize(width: 500, height: 300)
        window.maxSize = NSSize(width: 500, height: 300)
        window.orderOut(nil) // fenêtre cachée au lancement

        // 2️⃣ Création de l’icône dans la barre de menu
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "mic.fill", accessibilityDescription: "MicVolumeLock")
            button.action = #selector(toggleWindow)
            button.target = self
        }

        // Menu optionnel sur clic droit
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Show Window", action: #selector(showWindow), keyEquivalent: "S"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q"))
        statusItem.menu = menu
    }


    // Affiche / cache la fenêtre
    @objc func toggleWindow() {
        if window.isVisible {
            window.orderOut(nil)
        } else {
            showWindow()
        }
    }

    @objc func showWindow() {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func quitApp() {
        NSApp.terminate(nil)
    }
}
