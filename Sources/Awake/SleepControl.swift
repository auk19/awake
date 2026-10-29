import Foundation

/// Wraps `pmset disablesleep`, which keeps the Mac awake even with the lid closed.
/// Changing it needs root, so it runs through `sudo -n` and relies on the narrow
/// sudoers rule installed by scripts/setup-sudoers.sh.
enum SleepControl {
    static let pmset = "/usr/bin/pmset"

    /// True when lid-close sleep is currently disabled system-wide.
    static func isSleepDisabled() -> Bool {
        // `pmset -g` only lists "SleepDisabled 1" while it is turned on.
        let output = run(pmset, ["-g"]).output
        for line in output.split(separator: "\n") {
            let fields = line.split(whereSeparator: { $0 == " " || $0 == "\t" })
            if fields.first == "SleepDisabled" {
                return fields.dropFirst().first == "1"
            }
        }
        return false
    }

    /// True when the sudoers rule lets us change the setting without a password.
    static func isAuthorized() -> Bool {
        run("/usr/bin/sudo", ["-n", "-l", pmset, "-a", "disablesleep", "0"]).status == 0
            && run("/usr/bin/sudo", ["-n", "-l", pmset, "-a", "disablesleep", "1"]).status == 0
    }

    /// Returns nil on success, or an error message.
    @discardableResult
    static func setSleepDisabled(_ disabled: Bool) -> String? {
        let result = run("/usr/bin/sudo", ["-n", pmset, "-a", "disablesleep", disabled ? "1" : "0"])
        if result.status == 0 { return nil }
        let message = result.output.trimmingCharacters(in: .whitespacesAndNewlines)
        return message.isEmpty ? "pmset failed (exit \(result.status))" : message
    }

    /// Turns the display off now, like the display-sleep timer running out. Needs no root.
    static func sleepDisplayNow() {
        run(pmset, ["displaysleepnow"])
    }

    @discardableResult
    private static func run(_ path: String, _ arguments: [String]) -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
        } catch {
            return (-1, error.localizedDescription)
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(bytes: data, encoding: .utf8) ?? "")
    }
}
