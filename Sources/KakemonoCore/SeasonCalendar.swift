import Foundation

/// Where a given day falls among the 二十四節気 and 七十二候.
public struct SeasonDay: Sendable, Equatable {
    /// The day itself (start of day in the calendar's time zone).
    public let date: Date
    /// 0–23, 立春 = 0.
    public let sekkiIndex: Int
    /// 0–71, 東風解凍 = 0.
    public let koIndex: Int
    /// The exact moments the current 節気 / 候 began and the next ones begin.
    public let sekkiStart: Date
    public let sekkiNext: Date
    public let koStart: Date
    public let koNext: Date
    /// Whole days from `date` to the day the next 候 begins (at least 1).
    public let daysUntilNextKo: Int

    public var sekki: Sekki { KoTable.sekki[sekkiIndex] }
    public var ko: Ko { KoTable.ko[koIndex] }
    public var nextKo: Ko { KoTable.ko[(koIndex + 1) % 72] }
    /// 初候・次候・末候.
    public var koPhase: String { ["初候", "次候", "末候"][koIndex % 3] }
}

public struct SeasonCalendar: Sendable {
    public var calendar: Calendar

    public init(timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        self.calendar = calendar
    }

    /// The 節気 and 候 of the day containing `date`.
    ///
    /// As in printed calendars, a 節気 / 候 belongs to the whole day that
    /// contains the moment it begins, so the day is judged by its last moment.
    public func day(containing date: Date) -> SeasonDay {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        let lastMoment = end.addingTimeInterval(-1)

        let fromRisshun = SolarLongitude.normalize(
            SolarLongitude.longitude(at: lastMoment) - KoTable.firstLongitude)
        let koIndex = min(71, Int(fromRisshun / 5))
        let sekkiIndex = koIndex / 3

        func longitude(ko: Int) -> Double {
            SolarLongitude.normalize(KoTable.firstLongitude + Double(ko) * 5)
        }

        let koStart = SolarLongitude.previousMoment(of: longitude(ko: koIndex), before: lastMoment)
        let koNext = SolarLongitude.nextMoment(of: longitude(ko: koIndex + 1), after: lastMoment)
        let sekkiStart = SolarLongitude.previousMoment(of: longitude(ko: sekkiIndex * 3), before: lastMoment)
        let sekkiNext = SolarLongitude.nextMoment(of: longitude(ko: sekkiIndex * 3 + 3), after: lastMoment)

        let days = calendar.dateComponents(
            [.day], from: start, to: calendar.startOfDay(for: koNext)).day ?? 1

        return SeasonDay(
            date: start, sekkiIndex: sekkiIndex, koIndex: koIndex,
            sekkiStart: sekkiStart, sekkiNext: sekkiNext,
            koStart: koStart, koNext: koNext,
            daysUntilNextKo: max(1, days))
    }

    /// The start of the day after `date` — when the app should look again.
    public func nextDay(after date: Date) -> Date {
        calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date))!
    }
}
