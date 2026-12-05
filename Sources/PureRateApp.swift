import AppKit
import SwiftUI

final class PureRateAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.appearance = NSAppearance(named: .aqua)
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows {
                window.makeKeyAndOrderFront(self)
            }
        }
        return true
    }
}

@main
struct PureRateApp: App {
    @NSApplicationDelegateAdaptor(PureRateAppDelegate.self) var appDelegate
    @StateObject private var viewModel = ConverterViewModel()

    var body: some Scene {
        WindowGroup("PureRate") {
            ContentView(viewModel: viewModel)
                .background(WindowConfigurator())
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu("汇率") {
                Button("立即刷新实时汇率") {
                    Task { await viewModel.refreshRates() }
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("互换源币种与目标币种") {
                    viewModel.swapCurrencies()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])

                Button("复制换算结果") {
                    viewModel.copyPrimaryResult()
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])
            }
        }
    }
}

private struct WindowConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                window.appearance = NSAppearance(named: .aqua)
                window.backgroundColor = NSColor(calibratedRed: 0.985, green: 0.988, blue: 0.994, alpha: 1.0)
                window.titlebarAppearsTransparent = true
                window.isMovableByWindowBackground = true
                window.standardWindowButton(.miniaturizeButton)?.isHidden = false
                window.standardWindowButton(.zoomButton)?.isHidden = false
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
