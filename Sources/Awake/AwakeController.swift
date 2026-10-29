import AppKit
import Foundation
import UserNotifications

/// How hot the Mac may get before the heat guard ends the session.
/// Values match ProcessInfo.ThermalState raw values.
enum HeatLimit: Int, CaseIterable, Identifiable {
    case fair = 1
    case serious = 2
    case critical = 3

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .fair: "Fair (strict)"
        case .serious: "Serious (recommended)"
        case .critical: "Critical (last resort)"
        }
    }
}

extension ProcessInfo.ThermalState {
    var label: String {
        switch self {
        case .nominal: "Cool"
        case .fair: "Warm"
        case .serious: "Hot"
        case .critical: "Critical"
        @unknown default: "Unknown"
        }
    }
}

@MainActor
final class AwakeController: ObservableObject {
    @Published private(set) var isAwake = false
    @Published private(set) var endsAt: Date?
    @Published private(set) var thermal = ProcessInfo.processInfo.thermalState
    @Published private(set) var battery = BatteryStatus.read()
    @Published private(set) var authorized = SleepControl.isAuthorized()
    @Published private(set) var message: String?
    @Published private(set) var now = Date()

    @Published var heatLimit: HeatLimit {
        didSet { defaults.set(heatLimit.rawValue, forKey: "heatLimit") }
    }
    /// End the session when on battery below this percent. 0 turns the guard off.
    @Published var batteryFloor: Int {
        didSet { defaults.set(batteryFloor, forKey: "batteryFloor") }
    }

    static let durations: [(label: String, seconds: TimeInterval?)] = [
        ("1 minute (test)", 60),
        ("30 minutes", 30 * 60),
        ("1 hour", 60 * 60),
        ("2 hours", 2 * 60 * 60),
        ("4 hours", 4 * 60 * 60),
        ("8 hours", 8 * 60 * 60),
        ("Until I stop it", nil),
    ]
    static let batteryFloors = [0, 10, 20, 30, 50]

    private let defaults = UserDefaults.standard
    private var timer: Timer?
    private var lid = LidWatcher(lidClosed: Lid.isClosed())
    /// Held during a session so App Nap can't stretch the tick. Doesn't affect display or system sleep.
    private var activity: NSObjectProtocol?

    init() {
        heatLimit = HeatLimit(rawValue: defaults.integer(forKey: "heatLimit")) ?? .serious
        batteryFloor = defaults.object(forKey: "batteryFloor") as? Int ?? 20

        // A previous run may have crashed while awake. Never start up with sleep still disabled.
        if SleepControl.isSleepDisabled(), let error = SleepControl.setSleepDisabled(false) {
            message = "Couldn't restore sleep: \(error)"
        }

        NotificationCenter.default.addObserver(
            forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { _ in
            // Quitting must always hand sleep back to macOS.
            SleepControl.setSleepDisabled(false)
        }

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }

        timer = Ticker.schedule(every: 10) { [weak self] in
            Task { @MainActor in self?.tick() }
        }
    }

    var menuBarSymbol: String {
        if !isAwake { return "moon.zzz" }
        return thermal.rawValue >= ProcessInfo.ThermalState.fair.rawValue ? "thermometer.medium" : "cup.and.saucer.fill"
    }

    var statusText: String {
        guard isAwake else { return "Sleeping normally" }
        guard let endsAt else { return "Awake until you stop it" }
        return "Awake, \(Self.format(endsAt.timeIntervalSince(now))) left"
    }

    var batteryText: String {
        guard let percent = battery.percent else { return "Battery: none" }
        return "Battery: \(percent)%" + (battery.onBattery ? " (on battery)" : " (plugged in)")
    }

    func start(for seconds: TimeInterval?) {
        refresh()
        if let reason = guardReason() {
            message = "Not started: \(reason)"
            return
        }
        if let error = SleepControl.setSleepDisabled(true) {
            authorized = SleepControl.isAuthorized()
            message = authorized ? "Couldn't keep awake: \(error)" : nil
            return
        }
        isAwake = true
        endsAt = seconds.map { Date().addingTimeInterval($0) }
        message = nil
        if activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep, reason: "Awake session guards")
        }
    }

    func stop() {
        end(reason: nil)
    }

    func recheckSetup() {
        authorized = SleepControl.isAuthorized()
    }

    private func end(reason: String?) {
        if let error = SleepControl.setSleepDisabled(false) {
            message = "Couldn't restore sleep: \(error)"
            notify("Couldn't restore sleep", error)
            return
        }
        isAwake = false
        endsAt = nil
        message = reason
        if let activity {
            ProcessInfo.processInfo.endActivity(activity)
            self.activity = nil
        }
        if let reason { notify("Your Mac can sleep again", reason) }
    }

    private func refresh() {
        now = Date()
        thermal = ProcessInfo.processInfo.thermalState
        battery = BatteryStatus.read()
    }

    /// Why a session shouldn't run right now, or nil if it's fine.
    private func guardReason() -> String? {
        if thermal.rawValue >= heatLimit.rawValue {
            return "Mac is \(thermal.label.lowercased()), heat guard tripped"
        }
        if batteryFloor > 0, battery.onBattery, let percent = battery.percent, percent <= batteryFloor {
            return "battery at \(percent)%, below \(batteryFloor)%"
        }
        return nil
    }

    private func tick() {
        refresh()
        if lid.update(lidClosed: Lid.isClosed(), isAwake: isAwake, hasExternalDisplay: Lid.hasExternalDisplay()) {
            SleepControl.sleepDisplayNow()
        }
        guard isAwake else { return }
        if let reason = guardReason() {
            end(reason: reason.prefix(1).uppercased() + reason.dropFirst())
        } else if let endsAt, endsAt <= now {
            end(reason: "Timer finished")
        }
    }

    private func notify(_ title: String, _ body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    private static func format(_ interval: TimeInterval) -> String {
        let minutes = max(0, Int(interval / 60))
        return minutes >= 60 ? "\(minutes / 60)h \(minutes % 60)m" : "\(minutes)m"
    }
}
