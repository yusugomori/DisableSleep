import SwiftUI

@main
struct DisableSleepApp: App {
    @StateObject private var model = SleepModel()

    var body: some Scene {
        MenuBarExtra {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(model.isDisabled ? Color.red : Color.green)
                        .frame(width: 8, height: 8)
                    Text("Sleep: \(model.isDisabled ? "DISABLED" : "ENABLED")")
                        .font(.system(size: 13, weight: .medium))
                }
                .padding(.horizontal, 10)
                .padding(.top, 6)

                Divider()

                Button(model.isDisabled ? "Enable Sleep" : "Disable Sleep") {
                    model.toggle()
                }
                .disabled(model.isWorking)

                Button("Refresh") { model.refresh() }

                Divider()

                Button("Quit") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .onAppear { model.refresh() }
        } label: {
            Image(systemName: model.isDisabled ? "bolt.fill" : "zzz")
        }
        .menuBarExtraStyle(.menu)
    }
}

@MainActor
final class SleepModel: ObservableObject {
    @Published var isDisabled: Bool = false
    @Published var isWorking: Bool = false

    func refresh() {
        let output = runCapture("/usr/bin/pmset", ["-g"]) ?? ""
        var found = false
        for raw in output.split(separator: "\n") {
            let line = raw.lowercased()
            // `pmset -a disablesleep N` is shown in `pmset -g` as `SleepDisabled N`
            guard line.contains("sleepdisabled") else { continue }
            let parts = raw.split(whereSeparator: { $0 == " " || $0 == "\t" })
            if let last = parts.last, let val = Int(last) {
                self.isDisabled = (val == 1)
                found = true
                break
            }
        }
        if !found { self.isDisabled = false }
    }

    func toggle() {
        guard !isWorking else { return }
        isWorking = true
        let newValue = isDisabled ? 0 : 1
        let shell = "/usr/bin/pmset -a disablesleep \(newValue)"
        let script = """
        do shell script "\(shell)" with administrator privileges
        """
        Task.detached {
            let task = Process()
            task.launchPath = "/usr/bin/osascript"
            task.arguments = ["-e", script]
            task.standardError = Pipe()
            try? task.run()
            task.waitUntilExit()
            await MainActor.run { [weak self] in
                self?.isWorking = false
                self?.refresh()
            }
        }
    }

    private func runCapture(_ path: String, _ args: [String]) -> String? {
        let task = Process()
        task.launchPath = path
        task.arguments = args
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = Pipe()
        do {
            try task.run()
            task.waitUntilExit()
        } catch {
            return nil
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)
    }
}
