import CoreGraphics
import IOKit

/// With `disablesleep` on, closing the lid no longer turns the display off; it stays lit until
/// the display-sleep idle timer runs out. This decides when to turn it off ourselves.
struct LidWatcher {
    /// Lid closed with no external display in use: the screen is lit for nobody.
    private var wasUnseen: Bool

    init(lidClosed: Bool) {
        wasUnseen = lidClosed
    }

    /// True during a session when the display has just become unseen: the lid closed, or the last
    /// external display was unplugged with the lid already closed.
    mutating func update(lidClosed: Bool, isAwake: Bool, hasExternalDisplay: Bool) -> Bool {
        let unseen = lidClosed && !hasExternalDisplay
        defer { wasUnseen = unseen }
        return unseen && !wasUnseen && isAwake
    }
}

enum Lid {
    /// True when the lid is closed. False on Macs without a lid.
    static func isClosed() -> Bool {
        let rootDomain = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        guard rootDomain != 0 else { return false }
        defer { IOObjectRelease(rootDomain) }
        let state = IORegistryEntryCreateCFProperty(rootDomain, "AppleClamshellState" as CFString, nil, 0)
        return state?.takeRetainedValue() as? Bool ?? false
    }

    /// True when a display other than the built-in one is connected.
    static func hasExternalDisplay() -> Bool {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        guard CGGetOnlineDisplayList(UInt32(ids.count), &ids, &count) == .success else { return false }
        return ids.prefix(Int(count)).contains { CGDisplayIsBuiltin($0) == 0 }
    }
}
