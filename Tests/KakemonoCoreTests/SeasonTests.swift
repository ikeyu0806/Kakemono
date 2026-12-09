import Foundation
import Testing
@testable import KakemonoCore

private let jst = TimeZone(identifier: "Asia/Tokyo")!

private func utc(_ s: String) -> Date {
    let f = ISO8601DateFormatter()
    return f.date(from: s)!
}

private func jstDay(_ y: Int, _ m: Int, _ d: Int, hour: Int = 12) -> Date {
    var c = Calendar(identifier: .gregorian)
    c.timeZone = jst
    return c.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
}

@Suite("太陽黄経")
struct SolarLongitudeTests {
    /// Equinoxes and solstices (UTC, to the minute) from the 国立天文台 calendar.
    /// The approximation is good to about 3 minutes.
    @Test(arguments: [
        ("2024-03-20T03:06:00Z", 0.0),
        ("2024-12-21T09:21:00Z", 270.0),
        ("2025-03-20T09:01:00Z", 0.0),
        ("2025-06-21T02:42:00Z", 90.0),
        ("2025-09-22T18:19:00Z", 180.0),
        ("2025-12-21T15:03:00Z", 270.0),
        ("2026-03-20T14:46:00Z", 0.0),
        ("2026-06-21T08:24:00Z", 90.0),
        ("2026-09-23T00:05:00Z", 180.0),
        ("2026-12-21T20:50:00Z", 270.0),
    ])
    func equinoxesAndSolstices(expected: String, longitude: Double) {
        let found = SolarLongitude.moment(of: longitude, near: utc(expected).addingTimeInterval(3 * 86_400))
        let error = abs(found.timeIntervalSince(utc(expected)))
        #expect(error < 180, "\(longitude)°: off by \(Int(error)) s")
    }

    @Test func nextAndPreviousBracketTheDate() {
        let now = utc("2026-12-09T03:00:00Z")
        let prev = SolarLongitude.previousMoment(of: 255, before: now)
        let next = SolarLongitude.nextMoment(of: 270, after: now)
        #expect(prev < now && now < next)
        #expect(next.timeIntervalSince(utc("2026-12-21T20:50:00Z")).magnitude < 120)
        #expect(SolarLongitude.nextMoment(of: 255, after: now) > utc("2027-12-01T00:00:00Z"))
    }
}

@Suite("二十四節気と七十二候")
struct SeasonCalendarTests {
    let seasons = SeasonCalendar(timeZone: jst)

    /// The first day of every 節気 in 2026 (JST), from the 国立天文台 暦要項.
    @Test func sekkiDays2026() {
        let starts: [(String, Int, Int)] = [
            ("小寒", 1, 5), ("大寒", 1, 20), ("立春", 2, 4), ("雨水", 2, 19),
            ("啓蟄", 3, 5), ("春分", 3, 20), ("清明", 4, 5), ("穀雨", 4, 20),
            ("立夏", 5, 5), ("小満", 5, 21), ("芒種", 6, 6), ("夏至", 6, 21),
            ("小暑", 7, 7), ("大暑", 7, 23), ("立秋", 8, 7), ("処暑", 8, 23),
            ("白露", 9, 7), ("秋分", 9, 23), ("寒露", 10, 8), ("霜降", 10, 23),
            ("立冬", 11, 7), ("小雪", 11, 22), ("大雪", 12, 7), ("冬至", 12, 22),
        ]
        for (name, m, d) in starts {
            let first = seasons.day(containing: jstDay(2026, m, d))
            let before = seasons.day(containing: jstDay(2026, m, d - 1))
            #expect(first.sekki.name == name, "\(m)/\(d) should begin \(name), got \(first.sekki.name)")
            #expect(before.sekki.name != name, "\(m)/\(d - 1) should still be before \(name)")
        }
    }

    @Test func todayIsTaisetsuHeisokuSeito() {
        let day = seasons.day(containing: jstDay(2026, 12, 9))
        #expect(day.sekki.name == "大雪")
        #expect(day.ko.name == "閉塞成冬")
        #expect(day.koPhase == "初候")
        #expect(day.nextKo.name == "熊蟄穴")
        #expect(day.daysUntilNextKo == 3)
    }

    @Test func midnightBelongsToTheDay() {
        // 冬至 2026 begins at 05:50 JST on 12/22: the whole of 12/22 is 冬至,
        // even its first minute, and 12/21 23:59 is still 大雪.
        #expect(seasons.day(containing: jstDay(2026, 12, 22, hour: 0)).sekki.name == "冬至")
        #expect(seasons.day(containing: jstDay(2026, 12, 21, hour: 23)).sekki.name == "大雪")
    }

    @Test func everyKoFollowsTheLast() {
        var day = seasons.day(containing: jstDay(2026, 1, 1))
        var seen = Set<Int>()
        var date = jstDay(2026, 1, 1)
        for _ in 0..<366 {
            let next = seasons.day(containing: date)
            if next.koIndex != day.koIndex {
                #expect(next.koIndex == (day.koIndex + 1) % 72)
            }
            #expect((3...6).contains(Int(next.koNext.timeIntervalSince(next.koStart) / 86_400) + 1))
            seen.insert(next.koIndex)
            day = next
            date = date.addingTimeInterval(86_400)
        }
        #expect(seen.count == 72)
    }
}

@Suite("和色と差し色")
struct ColorTests {
    @Test func tableIsComplete() {
        #expect(KoTable.sekki.count == 24)
        #expect(KoTable.ko.count == 72)
        #expect(Set(KoTable.ko.map(\.name)).count == 72)
        #expect(KoTable.ko.allSatisfy { !$0.phrase.isEmpty && $0.hex <= 0xFFFFFF })
    }

    @Test func oklchRoundTrips() {
        for ko in KoTable.ko {
            #expect(OKLCH(RGB(hex: ko.hex)).clippedRGB.hex == ko.hex, "\(ko.colorName)")
        }
    }

    /// Feeding in 抹茶 gives back (nearly) the apps' own accents.
    @Test func matchaGivesBackTheAppsOwnAccents() {
        func distance(_ a: String, _ b: UInt32) -> Double {
            let x = OKLCH(RGB(hex: UInt32(a.dropFirst(), radix: 16)!)), y = OKLCH(RGB(hex: b))
            let (ax, ay) = (x.c * cos(x.h * .pi / 180), x.c * sin(x.h * .pi / 180))
            let (bx, by) = (y.c * cos(y.h * .pi / 180), y.c * sin(y.h * .pi / 180))
            return ((x.l - y.l) * (x.l - y.l) + (ax - bx) * (ax - bx) + (ay - by) * (ay - by)).squareRoot()
        }
        let day = SeasonAccent.day(for: 0x9AAA8C)
        #expect(day.accent == "#9AAA8C")
        for (hex, ref) in zip([day.accent, day.accentSoft, day.accentText], SeasonAccent.matchaDay) {
            #expect(distance(hex, ref) < 0.01, "\(hex)")
        }
        let night = SeasonAccent.night(for: 0x8FA27E)
        #expect(night.accent == "#8FA27E")
        for (hex, ref) in zip([night.accent, night.accentSoft, night.accentText], SeasonAccent.matchaNight) {
            #expect(distance(hex, ref) < 0.01, "\(hex)")
        }
    }

    @Test func accentsKeepTheMatchaLightness() {
        let reference = SeasonAccent.matchaDay.map { OKLCH(RGB(hex: $0)).l }
        for ko in KoTable.ko {
            let set = SeasonAccent.day(for: ko.hex)
            for (hex, l) in zip([set.accent, set.accentSoft, set.accentText], reference) {
                let value = UInt32(hex.dropFirst(), radix: 16)!
                #expect(abs(OKLCH(RGB(hex: value)).l - l) < 0.01, "\(ko.colorName) \(hex)")
            }
        }
    }

    @Test func grayStaysGray() {
        let accent = SeasonAccent.day(for: 0x7B7C7D).accent  // 鉛色
        #expect(OKLCH(RGB(hex: UInt32(accent.dropFirst(), radix: 16)!)).c < 0.01)
    }
}

@Suite("season.json")
struct SeasonFileTests {
    @Test func encodesTheDocumentedShape() throws {
        let seasons = SeasonCalendar(timeZone: jst)
        let day = seasons.day(containing: jstDay(2026, 12, 9))
        let file = SeasonFile(day: day, calendar: seasons.calendar, now: jstDay(2026, 12, 9))
        #expect(file.date == "2026-12-09")
        #expect(file.sekki.start == "2026-12-07" && file.sekki.next == "2026-12-22")
        #expect(file.ko.index == 60 && file.ko.next == "2026-12-12")
        #expect(file.color.hex == "#7B7C7D")

        let json = try JSONSerialization.jsonObject(with: file.encoded()) as! [String: Any]
        let accent = json["accent"] as! [String: [String: String]]
        #expect(accent["day"]?["accentSoft"]?.hasPrefix("#") == true)
        #expect(accent["night"]?["accentText"]?.count == 7)
    }

    @Test func writesOnlyWhenSomethingChanges() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathComponent("season.json")
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        let seasons = SeasonCalendar(timeZone: jst)
        let day = seasons.day(containing: jstDay(2026, 12, 9))
        #expect(try SeasonFile(day: day, calendar: seasons.calendar).write(to: url))
        #expect(try !SeasonFile(day: day, calendar: seasons.calendar, now: Date().addingTimeInterval(60)).write(to: url))
        let next = seasons.day(containing: jstDay(2026, 12, 10))
        #expect(try SeasonFile(day: next, calendar: seasons.calendar).write(to: url))
    }
}
