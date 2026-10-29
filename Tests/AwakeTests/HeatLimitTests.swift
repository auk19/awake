import Foundation
import Testing

@testable import Awake

/// guardReason() compares HeatLimit and ThermalState by raw value, so they must line up.
@Test func heatLimitsMatchThermalStates() {
    #expect(HeatLimit.fair.rawValue == ProcessInfo.ThermalState.fair.rawValue)
    #expect(HeatLimit.serious.rawValue == ProcessInfo.ThermalState.serious.rawValue)
    #expect(HeatLimit.critical.rawValue == ProcessInfo.ThermalState.critical.rawValue)
}
