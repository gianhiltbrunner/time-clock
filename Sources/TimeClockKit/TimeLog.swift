import Foundation

/// One stretch of work between a start and a stop.
public struct Session: Equatable {
    public let start: Date
    public let end: Date

    public init(start: Date, end: Date) {
        self.start = start
        self.end = end
    }

    public var duration: TimeInterval { end.timeIntervalSince(start) }
}

/// The CSV file with one row per day, `date,hours`: the summed time the clock ran that day,
/// in local time. Every stop adds its session to the row of its day.
public struct TimeLog {
    public static let header = "date,hours"

    public let url: URL
    public let calendar: Calendar

    public init(url: URL, calendar: Calendar = .current) {
        self.url = url
        self.calendar = calendar
    }

    /// Splits a session at midnight, so each part belongs to one day.
    public func splitAtMidnight(_ session: Session) -> [Session] {
        var parts: [Session] = []
        var start = session.start
        while start < session.end {
            let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: start))!
            let end = min(midnight, session.end)
            parts.append(Session(start: start, end: end))
            start = end
        }
        return parts
    }

    /// Adds a session to the totals of its day (or days) and rewrites the file, sorted by date.
    public func add(_ session: Session) throws {
        var totals = readTotals()
        for part in splitAtMidnight(session) {
            totals[dayKey(part.start), default: 0] += part.duration / 3600
        }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(render(totals).utf8).write(to: url, options: .atomic)
    }

    /// Hours logged for the day that contains `day`.
    public func loggedHours(on day: Date) -> Double {
        readTotals()[dayKey(day)] ?? 0
    }

    func render(_ totals: [String: Double]) -> String {
        let rows = totals.keys.sorted().map { key in
            key + "," + String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), totals[key]!)
        }
        return ([Self.header] + rows).map { $0 + "\n" }.joined()
    }

    /// Reads the day totals back. Rows that do not parse are skipped.
    func readTotals() -> [String: Double] {
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return [:] }
        var totals: [String: Double] = [:]
        for line in text.split(whereSeparator: \.isNewline).dropFirst() {
            let fields = line.split(separator: ",", omittingEmptySubsequences: false)
            guard fields.count >= 2, let hours = Double(fields[1]) else { continue }
            totals[String(fields[0]), default: 0] += hours
        }
        return totals
    }

    private func dayKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.calendar = calendar
        f.timeZone = calendar.timeZone
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
