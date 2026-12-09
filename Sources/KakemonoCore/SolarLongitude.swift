import Foundation

/// The Sun's apparent ecliptic longitude, and the moments it reaches a given
/// longitude. This is all the astronomy the 二十四節気 and 七十二候 need.
public enum SolarLongitude {
    /// Julian Day of the Unix epoch (1970-01-01T00:00:00Z).
    static let unixEpochJD = 2_440_587.5

    /// ΔT = TT − UT in seconds. About 69 s through the 2020s; an error of a
    /// few seconds here moves a 節気 by a few seconds, so a constant is enough.
    static let deltaT = 69.2

    /// Mean motion of the apparent longitude, degrees per day.
    static let degreesPerDay = 360.0 / 365.242_19

    /// Periodic terms of 長沢工's approximation: (amplitude°, phase°, rate°/Julian year).
    private static let terms: [(Double, Double, Double)] = [
        (0.0200, 355.05, 719.981),
        (0.0048, 234.95, 19.341),
        (0.0020, 247.1, 329.64),
        (0.0018, 297.8, 4452.67),
        (0.0018, 251.3, 0.20),
        (0.0015, 343.2, 450.37),
        (0.0013, 81.4, 225.18),
        (0.0008, 132.5, 659.29),
        (0.0007, 153.3, 90.38),
        (0.0007, 206.8, 30.35),
        (0.0006, 29.8, 337.18),
        (0.0005, 207.4, 1.50),
        (0.0005, 291.2, 22.81),
        (0.0004, 234.9, 315.56),
        (0.0004, 157.3, 299.30),
        (0.0004, 21.1, 720.02),
        (0.0003, 352.5, 1079.97),
        (0.0003, 329.7, 44.43),
    ]

    /// Apparent longitude of the Sun at `date`, in degrees within [0, 360).
    public static func longitude(at date: Date) -> Double {
        let jdUT = date.timeIntervalSince1970 / 86_400 + unixEpochJD
        let jdTT = jdUT + deltaT / 86_400
        let t = (jdTT - 2_451_545.0) / 365.25  // Julian years from J2000.0

        var lambda = 280.4603 + 360.007_69 * t
        lambda += (1.9146 - 0.000_05 * t) * sinDeg(357.538 + 359.991 * t)
        for (amplitude, phase, rate) in terms {
            lambda += amplitude * sinDeg(phase + rate * t)
        }
        return normalize(lambda)
    }

    /// The moment nearest to `near` (within about half a year) when the Sun's
    /// longitude is `target` degrees.
    public static func moment(of target: Double, near: Date) -> Date {
        var date = near
        for _ in 0..<12 {
            let diff = signedDifference(target, longitude(at: date))
            let step = diff / degreesPerDay * 86_400
            date = date.addingTimeInterval(step)
            if abs(step) < 0.5 { break }
        }
        return date
    }

    /// The first moment after `date` when the longitude reaches `target`.
    public static func nextMoment(of target: Double, after date: Date) -> Date {
        let ahead = normalize(target - longitude(at: date))
        let guess = date.addingTimeInterval(ahead / degreesPerDay * 86_400)
        let found = moment(of: target, near: guess)
        // A guess just past the target would land on it again; step a year on.
        return found > date ? found : moment(of: target, near: found.addingTimeInterval(365.24 * 86_400))
    }

    /// The last moment at or before `date` when the longitude was `target`.
    public static func previousMoment(of target: Double, before date: Date) -> Date {
        let behind = normalize(longitude(at: date) - target)
        let guess = date.addingTimeInterval(-behind / degreesPerDay * 86_400)
        let found = moment(of: target, near: guess)
        return found <= date.addingTimeInterval(1) ? found : moment(of: target, near: found.addingTimeInterval(-365.24 * 86_400))
    }

    static func normalize(_ degrees: Double) -> Double {
        let r = degrees.truncatingRemainder(dividingBy: 360)
        return r < 0 ? r + 360 : r
    }

    /// `a − b` folded into (−180, 180].
    static func signedDifference(_ a: Double, _ b: Double) -> Double {
        let d = normalize(a - b)
        return d > 180 ? d - 360 : d
    }

    private static func sinDeg(_ degrees: Double) -> Double {
        sin(normalize(degrees) * .pi / 180)
    }
}
