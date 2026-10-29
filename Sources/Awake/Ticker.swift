import Foundation

/// Creates the repeating timer every session rule hangs off.
enum Ticker {
    /// Fires in the run loop's common modes, so it keeps going while a menu is open (event-tracking mode);
    /// `Timer.scheduledTimer` would only fire in the default mode.
    static func schedule(
        every interval: TimeInterval, on runLoop: RunLoop = .main, _ action: @escaping () -> Void
    ) -> Timer {
        let timer = Timer(timeInterval: interval, repeats: true) { _ in action() }
        runLoop.add(timer, forMode: .common)
        return timer
    }
}
