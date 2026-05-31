import AppKit
import Foundation

@MainActor
public final class WallpaperSetter {
    public init() {}

    public func setDesktopImage(_ url: URL) throws {
        let screens = NSScreen.screens.isEmpty ? [NSScreen.main].compactMap { $0 } : NSScreen.screens

        for screen in screens {
            try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:])
        }
    }
}
