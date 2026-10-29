import Testing

@testable import Awake

@Test func closingLidDuringSessionTurnsDisplayOff() {
    var lid = LidWatcher(lidClosed: false)
    let turnOff = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: false)
    #expect(turnOff)
}

@Test func lidStayingClosedDoesNotTurnDisplayOffAgain() {
    // Only the edge counts, so waking the display with the lid shut (e.g. a Bluetooth keyboard) sticks.
    var lid = LidWatcher(lidClosed: false)
    _ = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: false)
    let turnOff = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: false)
    #expect(!turnOff)
}

@Test func closingLidAgainAfterOpeningTurnsDisplayOffAgain() {
    var lid = LidWatcher(lidClosed: true)
    _ = lid.update(lidClosed: false, isAwake: true, hasExternalDisplay: false)
    let turnOff = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: false)
    #expect(turnOff)
}

@Test func closingLidWithoutSessionLeavesItToMacOS() {
    var lid = LidWatcher(lidClosed: false)
    let turnOff = lid.update(lidClosed: true, isAwake: false, hasExternalDisplay: false)
    #expect(!turnOff)
}

@Test func closingLidWithExternalDisplayKeepsItOn() {
    // Clamshell mode with a monitor: the external display is the one being used.
    var lid = LidWatcher(lidClosed: false)
    let turnOff = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: true)
    #expect(!turnOff)
}

@Test func unpluggingExternalDisplayWithLidClosedTurnsDisplayOff() {
    // Undock and go: the lid was closed while the monitor was in use, then the monitor was unplugged.
    var lid = LidWatcher(lidClosed: false)
    _ = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: true)
    let turnOff = lid.update(lidClosed: true, isAwake: true, hasExternalDisplay: false)
    #expect(turnOff)
}
