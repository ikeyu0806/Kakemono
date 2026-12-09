import Foundation

/// The shape of `season.json`, read by Temae, Chanoma and 茶会記.
public struct SeasonFile: Codable, Sendable, Equatable {
    public struct Span: Codable, Sendable, Equatable {
        public var index: Int
        public var name: String
        public var reading: String
        /// The day it began and the day the next one begins ("yyyy-MM-dd").
        public var start: String
        public var next: String
        public var phrase: String?
    }

    public struct Color: Codable, Sendable, Equatable {
        public var name: String
        public var reading: String
        public var hex: String
    }

    public struct Accents: Codable, Sendable, Equatable {
        public var day: AccentSet
        public var night: AccentSet
    }

    public var version: Int
    public var updatedAt: String
    public var date: String
    public var sekki: Span
    public var ko: Span
    public var color: Color
    public var accent: Accents

    public init(day: SeasonDay, calendar: Calendar, now: Date = Date()) {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = calendar
        dateFormatter.timeZone = calendar.timeZone
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let iso = ISO8601DateFormatter()
        iso.timeZone = calendar.timeZone
        func ymd(_ d: Date) -> String { dateFormatter.string(from: d) }

        let ko = day.ko
        version = 1
        updatedAt = iso.string(from: now)
        date = ymd(day.date)
        sekki = Span(
            index: day.sekkiIndex, name: day.sekki.name, reading: day.sekki.reading,
            start: ymd(day.sekkiStart), next: ymd(day.sekkiNext), phrase: nil)
        self.ko = Span(
            index: day.koIndex, name: ko.name, reading: ko.reading,
            start: ymd(day.koStart), next: ymd(day.koNext), phrase: ko.phrase)
        color = Color(name: ko.colorName, reading: ko.colorReading, hex: RGB(hex: ko.hex).hexString)
        accent = Accents(day: SeasonAccent.day(for: ko.hex), night: SeasonAccent.night(for: ko.hex))
    }

    /// `~/Library/Application Support/dev.ikeyu.kakemono/season.json`.
    public static var defaultURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("dev.ikeyu.kakemono", isDirectory: true)
            .appendingPathComponent("season.json")
    }

    public func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(self)
    }

    /// Writes atomically, so readers never see half a file. Skips the write
    /// when only `updatedAt` would change, so watchers are not woken for nothing.
    @discardableResult
    public func write(to url: URL = SeasonFile.defaultURL) throws -> Bool {
        if let old = try? JSONDecoder().decode(SeasonFile.self, from: Data(contentsOf: url)) {
            var same = old
            same.updatedAt = updatedAt
            if same == self { return false }
        }
        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try encoded().write(to: url, options: .atomic)
        return true
    }
}
