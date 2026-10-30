import Foundation
import Testing

@testable import Awake

@Test func tickerKeepsFiringWhileAMenuIsOpen() {
    // AppKit makes event tracking one of the main run loop's common modes; do the same for this thread's.
    CFRunLoopAddCommonMode(CFRunLoopGetCurrent(), CFRunLoopMode(RunLoop.Mode.eventTracking.rawValue as CFString))
    var fired = 0
    let timer = Ticker.schedule(every: 0.01, on: .current) { fired += 1 }
    defer { timer.invalidate() }

    // An open menu tracks events by running the run loop in event-tracking mode.
    RunLoop.current.run(mode: .eventTracking, before: Date().addingTimeInterval(0.5))
    #expect(fired > 0)
}

@Test func tickerFiresInTheDefaultMode() {
    var fired = 0
    let timer = Ticker.schedule(every: 0.01, on: .current) { fired += 1 }
    defer { timer.invalidate() }

    RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.5))
    #expect(fired > 0)
}
