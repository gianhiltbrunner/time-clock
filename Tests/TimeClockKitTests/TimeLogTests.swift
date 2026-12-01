import Foundation
import Testing
@testable import TimeClockKit

private var zurich: Calendar {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = TimeZone(identifier: "Europe/Zurich")!
    return c
}

private func at(_ text: String) -> Date {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.timeZone = zurich.timeZone
    f.dateFormat = "yyyy-MM-dd HH:mm:ss"
    return f.date(from: text)!
}

private func tempLog() -> TimeLog {
    let url = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString).appendingPathComponent("log.csv")
    return TimeLog(url: url, calendar: zurich)
}

@Test func sumsSessionsIntoOneRowPerDay() throws {
    let log = tempLog()
    try log.add(Session(start: at("2026-12-01 08:30:00"), end: at("2026-12-01 12:15:00")))
    try log.add(Session(start: at("2026-12-01 13:00:00"), end: at("2026-12-01 17:30:00")))
    try log.add(Session(start: at("2026-12-02 09:00:00"), end: at("2026-12-02 10:00:00")))
    let text = try String(contentsOf: log.url, encoding: .utf8)
    #expect(text == "date,hours\n2026-12-01,8.25\n2026-12-02,1.00\n")
    #expect(log.loggedHours(on: at("2026-12-01 20:00:00")) == 8.25)
    #expect(log.loggedHours(on: at("2026-12-03 09:00:00")) == 0)
}

@Test func splitsASessionAtMidnight() throws {
    let log = tempLog()
    try log.add(Session(start: at("2026-12-01 22:00:00"), end: at("2026-12-02 01:30:00")))
    let text = try String(contentsOf: log.url, encoding: .utf8)
    #expect(text == "date,hours\n2026-12-01,2.00\n2026-12-02,1.50\n")
}

@Test func keepsRowsSortedWhenAnEarlierDayIsAdded() throws {
    let log = tempLog()
    try log.add(Session(start: at("2026-12-02 09:00:00"), end: at("2026-12-02 10:00:00")))
    try log.add(Session(start: at("2026-11-30 09:00:00"), end: at("2026-11-30 09:30:00")))
    let text = try String(contentsOf: log.url, encoding: .utf8)
    #expect(text == "date,hours\n2026-11-30,0.50\n2026-12-02,1.00\n")
}
