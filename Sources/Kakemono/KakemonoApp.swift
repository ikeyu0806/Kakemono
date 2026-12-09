import AppKit
import KakemonoCore
import SwiftUI

@main
struct KakemonoApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    @State private var model = SeasonModel()

    var body: some Scene {
        MenuBarExtra {
            HangingScroll(model: model)
        } label: {
            Text(model.day.ko.name)
        }
        .menuBarExtraStyle(.window)
    }
}

/// Keeps the app out of the Dock even when run with `swift run`.
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        if let dir = ProcessInfo.processInfo.environment["KAKEMONO_SNAPSHOT"] {
            MainActor.assumeIsolated { Self.writeSnapshots(to: dir) }
            exit(0)
        }
    }

    /// `KAKEMONO_SNAPSHOT=<dir>`: renders the scroll in light and dark to
    /// PNG files and quits — for checking the look and for the README.
    @MainActor
    static func writeSnapshots(to dir: String) {
        let model = SeasonModel()
        for scheme in [ColorScheme.light, .dark] {
            let renderer = ImageRenderer(content: HangingScroll(model: model).environment(\.colorScheme, scheme))
            renderer.scale = 2
            guard let image = renderer.nsImage, let tiff = image.tiffRepresentation,
                  let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
            else { continue }
            let name = scheme == .light ? "day.png" : "night.png"
            try? png.write(to: URL(fileURLWithPath: dir).appendingPathComponent(name))
        }
    }
}
