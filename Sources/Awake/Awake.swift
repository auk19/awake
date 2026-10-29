import SwiftUI

@main
struct AwakeMain: App {
    @StateObject private var controller = AwakeController()

    var body: some Scene {
        MenuBarExtra {
            MenuContent(controller: controller)
        } label: {
            Image(systemName: controller.menuBarSymbol)
        }
    }
}

struct MenuContent: View {
    @ObservedObject var controller: AwakeController

    var body: some View {
        Text(controller.statusText)
        Text("Heat: \(controller.thermal.label)")
        Text(controller.batteryText)
        if let message = controller.message {
            Text(message)
        }

        Divider()

        if !controller.authorized {
            Text("Setup needed: run scripts/setup-sudoers.sh")
            Button("Check setup again") { controller.recheckSetup() }
        } else if controller.isAwake {
            Button("Stop (let Mac sleep)") { controller.stop() }
        } else {
            Menu("Stay awake for") {
                ForEach(AwakeController.durations, id: \.label) { duration in
                    Button(duration.label) { controller.start(for: duration.seconds) }
                }
            }
        }

        Divider()

        Picker("Heat guard", selection: $controller.heatLimit) {
            ForEach(HeatLimit.allCases) { limit in
                Text(limit.label).tag(limit)
            }
        }
        Picker("Battery guard", selection: $controller.batteryFloor) {
            ForEach(AwakeController.batteryFloors, id: \.self) { floor in
                Text(floor == 0 ? "Off" : "Stop below \(floor)%").tag(floor)
            }
        }

        Divider()

        Button("Quit (restores sleep)") { NSApplication.shared.terminate(nil) }
            .keyboardShortcut("q")
    }
}
