import Foundation
import IOKit.ps

struct BatteryStatus: Equatable {
    /// Charge percentage, or nil on Macs without a battery.
    var percent: Int?
    /// True when running on battery rather than the power adapter.
    var onBattery: Bool

    static func read() -> BatteryStatus {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue() else {
            return BatteryStatus(percent: nil, onBattery: false)
        }
        let providing = IOPSGetProvidingPowerSourceType(info)?.takeUnretainedValue() as String?
        let onBattery = providing == "Battery Power"

        var percent: Int?
        let sources = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] ?? []
        for source in sources {
            guard
                let description = IOPSGetPowerSourceDescription(info, source)?.takeUnretainedValue() as? [String: Any],
                let current = description[kIOPSCurrentCapacityKey] as? Int,
                let max = description[kIOPSMaxCapacityKey] as? Int, max > 0
            else { continue }
            percent = Int((Double(current) / Double(max) * 100).rounded())
            break
        }
        return BatteryStatus(percent: percent, onBattery: onBattery)
    }
}
