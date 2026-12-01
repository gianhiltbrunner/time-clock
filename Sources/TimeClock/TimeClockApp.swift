import AppKit
import SwiftUI
import TimeClockKit

@main
struct TimeClockApp: App {
    @StateObject private var model = Model()

    var body: some Scene {
        MenuBarExtra {
            Button(model.isRunning ? "Stop" : "Start") { model.toggle() }
                .keyboardShortcut("s")
            if let since = model.runningSince {
                Text("Running since \(since.formatted(date: .omitted, time: .shortened))")
            }
            Text("Today: \(Model.clock(model.todayHours))")
            if let error = model.lastError {
                Text("Could not write the CSV: \(error)")
            }
            Divider()
            Button("Open CSV") { NSWorkspace.shared.open(model.log.url) }
                .disabled(!FileManager.default.fileExists(atPath: model.log.url.path))
            Button("Show CSV in Finder") { NSWorkspace.shared.activateFileViewerSelecting([model.log.url]) }
            Divider()
            Button("Quit") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        } label: {
            HStack(spacing: 3) {
                Image(systemName: model.isRunning ? "clock.fill" : "clock")
                // Today's total, so a restart carries on from where the day stands.
                if model.isRunning { Text(Model.clock(model.todayHours)) }
            }
        }
    }
}

@MainActor
final class Model: ObservableObject {
    private static let runningKey = "runningSince"
    private static let exactKey = "exactHours"

    let log = TimeLog(url: FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Documents/time-clock.csv"))

    /// Kept in UserDefaults, so a running clock survives a quit or a restart.
    @Published private(set) var runningSince: Date? {
        didSet { UserDefaults.standard.set(runningSince, forKey: Self.runningKey) }
    }
    /// Unrounded totals of the days last written, so rounding the file to one decimal loses no time.
    private var exact: [String: Double] {
        get { UserDefaults.standard.dictionary(forKey: Self.exactKey) as? [String: Double] ?? [:] }
        set { UserDefaults.standard.set(newValue, forKey: Self.exactKey) }
    }
    @Published private(set) var now = Date()
    @Published private(set) var lastError: String?
    private var timer: Timer?

    init() {
        runningSince = UserDefaults.standard.object(forKey: Self.runningKey) as? Date
        timer = Timer.scheduledTimer(withTimeInterval: 20, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.now = Date() }
        }
    }

    var isRunning: Bool { runningSince != nil }

    /// Logged hours for today plus the part of the running session that falls on today.
    var todayHours: Double {
        let startOfToday = Calendar.current.startOfDay(for: now)
        let running = runningSince.map { max(0, now.timeIntervalSince(max($0, startOfToday))) / 3600 } ?? 0
        return log.loggedHours(on: now, exact: exact) + running
    }

    func toggle() {
        now = Date()
        if let since = runningSince {
            do {
                try log.add(Session(start: since, end: now), exact: &exact)
                lastError = nil
                runningSince = nil
            } catch {
                lastError = error.localizedDescription  // keep running, so no time is lost
            }
        } else {
            runningSince = now
        }
    }

    static func clock(_ hours: Double) -> String {
        let minutes = Int((hours * 60).rounded(.down))
        return String(format: "%d:%02d", minutes / 60, minutes % 60)
    }
}
