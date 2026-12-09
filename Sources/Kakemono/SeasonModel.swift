import AppKit
import KakemonoCore
import Observation

/// Today's 節気 and 候, kept current across midnight, sleep and time-zone
/// changes, and mirrored to season.json for the other tools.
@MainActor
@Observable
final class SeasonModel {
    private(set) var day: SeasonDay
    private(set) var lastWriteError: String?

    private var seasons = SeasonCalendar()
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []

    init() {
        day = SeasonCalendar().day(containing: Date())
        refresh()
        let center = NotificationCenter.default
        let workspace = NSWorkspace.shared.notificationCenter
        let names: [(NotificationCenter, Notification.Name)] = [
            (center, .NSCalendarDayChanged),
            (center, .NSSystemTimeZoneDidChange),
            (center, .NSSystemClockDidChange),
            (workspace, NSWorkspace.didWakeNotification),
        ]
        observers = names.map { center, name in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
    }

    func refresh() {
        let now = Date()
        seasons = SeasonCalendar(timeZone: .current)
        let today = seasons.day(containing: now)
        if today != day { day = today }
        do {
            try SeasonFile(day: today, calendar: seasons.calendar, now: now).write()
            lastWriteError = nil
        } catch {
            lastWriteError = error.localizedDescription
        }
        scheduleNextRefresh(after: now)
    }

    /// Wake a moment after the next midnight, in case the day-change
    /// notification is missed.
    private func scheduleNextRefresh(after now: Date) {
        timer?.invalidate()
        let fire = seasons.nextDay(after: now).addingTimeInterval(1)
        let timer = Timer(fire: fire, interval: 0, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        timer.tolerance = 30
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func revealSeasonFile() {
        NSWorkspace.shared.activateFileViewerSelecting([SeasonFile.defaultURL])
    }
}
