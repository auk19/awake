import CoreGraphics
import IOKit

/// With `disablesleep` on, closing the lid no longer turns the display off; it stays lit until
/// the display-sleep idle timer runs out. This decides when to turn it off ourselves.
struct LidWatcher {
    private var wasClosed: Bool

    init(lidClosed: Bool) {
        wasClosed = lidClosed
    }

    /// True when the lid has just closed during a session and nothing but the built-in display is in use.
    mutating func update(lidClosed: Bool, isAwake: Bool, hasExternalDisplay: Bool) -> Bool {
        defer { wasClosed = lidClosed }
        return lidClosed && !wasClosed && isAwake && !hasExternalDisplay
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
