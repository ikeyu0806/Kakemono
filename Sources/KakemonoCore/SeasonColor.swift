import Foundation

/// An sRGB color with components in 0...1.
public struct RGB: Sendable, Equatable {
    public var r, g, b: Double

    public init(r: Double, g: Double, b: Double) {
        self.r = r; self.g = g; self.b = b
    }

    public init(hex: UInt32) {
        self.init(
            r: Double((hex >> 16) & 0xFF) / 255,
            g: Double((hex >> 8) & 0xFF) / 255,
            b: Double(hex & 0xFF) / 255)
    }

    public var hex: UInt32 {
        func byte(_ v: Double) -> UInt32 { UInt32((min(1, max(0, v)) * 255).rounded()) }
        return byte(r) << 16 | byte(g) << 8 | byte(b)
    }

    /// "#RRGGBB".
    public var hexString: String { String(format: "#%06X", hex) }
}

/// OKLCH: perceptual lightness, chroma and hue (degrees).
public struct OKLCH: Sendable, Equatable {
    public var l, c, h: Double

    public init(l: Double, c: Double, h: Double) {
        self.l = l; self.c = c; self.h = h
    }

    public init(_ rgb: RGB) {
        func linear(_ v: Double) -> Double {
            v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        let r = linear(rgb.r), g = linear(rgb.g), b = linear(rgb.b)
        let l = cbrt(0.412_221_470_8 * r + 0.536_332_536_3 * g + 0.051_445_992_9 * b)
        let m = cbrt(0.211_903_498_2 * r + 0.680_699_545_1 * g + 0.107_396_956_6 * b)
        let s = cbrt(0.088_302_461_9 * r + 0.281_718_837_6 * g + 0.629_978_700_5 * b)
        let L = 0.210_454_255_3 * l + 0.793_617_785_0 * m - 0.004_072_046_8 * s
        let A = 1.977_998_495_1 * l - 2.428_592_205_0 * m + 0.450_593_709_9 * s
        let B = 0.025_904_037_1 * l + 0.782_771_766_2 * m - 0.808_675_766_0 * s
        self.l = L
        self.c = (A * A + B * B).squareRoot()
        let h = atan2(B, A) * 180 / .pi
        self.h = h < 0 ? h + 360 : h
    }

    /// The sRGB color, or nil when it lies outside the sRGB gamut.
    public var rgb: RGB? {
        let A = c * cos(h * .pi / 180), B = c * sin(h * .pi / 180)
        let l_ = l + 0.396_337_777_4 * A + 0.215_803_757_3 * B
        let m_ = l - 0.105_561_345_8 * A - 0.063_854_172_8 * B
        let s_ = l - 0.089_484_177_5 * A - 1.291_485_548_0 * B
        let l3 = l_ * l_ * l_, m3 = m_ * m_ * m_, s3 = s_ * s_ * s_
        let r = 4.076_741_662_1 * l3 - 3.307_711_591_3 * m3 + 0.230_969_929_2 * s3
        let g = -1.268_438_004_6 * l3 + 2.609_757_401_1 * m3 - 0.341_319_396_5 * s3
        let b = -0.004_196_086_3 * l3 - 0.703_418_614_7 * m3 + 1.707_614_701_0 * s3
        let eps = 1e-4
        guard [r, g, b].allSatisfy({ $0 >= -eps && $0 <= 1 + eps }) else { return nil }
        func gamma(_ v: Double) -> Double {
            let v = min(1, max(0, v))
            return v <= 0.003_130_8 ? 12.92 * v : 1.055 * pow(v, 1 / 2.4) - 0.055
        }
        return RGB(r: gamma(r), g: gamma(g), b: gamma(b))
    }

    /// The sRGB color, lowering chroma until it fits the gamut.
    public var clippedRGB: RGB {
        var color = self
        while color.c > 0 {
            if let rgb = color.rgb { return rgb }
            color.c = max(0, color.c - 0.002)
        }
        return color.rgb ?? RGB(r: l, g: l, b: l)
    }
}

/// The three accent roles Temae and Chanoma use.
public struct AccentSet: Sendable, Equatable, Codable {
    public var accent: String
    public var accentSoft: String
    public var accentText: String
}

/// Turns a season's 和色 into accents that sit as quietly on 生成り as the
/// apps' own 抹茶 accents: the hue comes from the season, the lightness and
/// chroma from 抹茶. Grayish seasons give grayish accents.
public enum SeasonAccent {
    /// Temae / Chanoma's 抹茶 accents, the reference for lightness and chroma.
    public static let matchaDay: [UInt32] = [0x9AAA8C, 0xDDE4D5, 0x33462C]
    public static let matchaNight: [UInt32] = [0x8FA27E, 0x34402F, 0xC9DDB6]

    public static func day(for hex: UInt32) -> AccentSet { derive(hex, reference: matchaDay) }
    public static func night(for hex: UInt32) -> AccentSet { derive(hex, reference: matchaNight) }

    static func derive(_ hex: UInt32, reference: [UInt32]) -> AccentSet {
        let source = OKLCH(RGB(hex: hex))
        let roles = reference.map { ref -> String in
            let r = OKLCH(RGB(hex: ref))
            let color = OKLCH(l: r.l, c: min(r.c, source.c), h: source.h)
            return color.clippedRGB.hexString
        }
        return AccentSet(accent: roles[0], accentSoft: roles[1], accentText: roles[2])
    }
}
