import KakemonoCore
import SwiftUI

/// The popover: a small hanging scroll (掛物) with today's 候.
struct HangingScroll: View {
    let model: SeasonModel
    @Environment(\.colorScheme) private var scheme

    private var day: SeasonDay { model.day }
    private var isNight: Bool { scheme == .dark }
    private var accents: AccentSet {
        isNight ? SeasonAccent.night(for: day.ko.hex) : SeasonAccent.day(for: day.ko.hex)
    }

    // 生成り・木肌・墨, as in Temae and Chanoma.
    private var paper: Color { isNight ? Color(hex: 0x191C18) : Color(hex: 0xF3EEE4) }
    private var mounting: Color { isNight ? Color(hex: 0x3A332A) : Color(hex: 0xB89B78) }
    private var ink: Color { isNight ? Color(hex: 0xE6E1D3) : Color(hex: 0x2E2B26) }
    private var muted: Color { isNight ? Color(hex: 0x8B9083) : Color(hex: 0x85827B) }

    var body: some View {
        VStack(spacing: 0) {
            scroll
            footer
        }
        .frame(width: 280)
        .background(isNight ? Color(hex: 0x1E221D) : Color(hex: 0xE7E6E4))
    }

    private var scroll: some View {
        VStack(spacing: 0) {
            // 天: the upper mounting, with two 風帯 in the season's accent.
            mounting
                .frame(height: 22)
                .overlay(alignment: .top) {
                    HStack(spacing: 56) {
                        futai
                        futai
                    }
                }
                .zIndex(1)

            content
                .padding(.horizontal, 22)
                .padding(.top, 36)
                .padding(.bottom, 18)
                .frame(maxWidth: .infinity)
                .background(paper)
                .padding(.horizontal, 10)
                .background(mounting.opacity(0.55))

            // 地: the lower mounting and the roller.
            mounting.frame(height: 26)
            Capsule()
                .fill(isNight ? Color(hex: 0x2A2520) : Color(hex: 0x5A4632))
                .frame(height: 8)
                .padding(.horizontal, -6)
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
    }

    private var futai: some View {
        Rectangle()
            .fill(Color(hex: accents.accent))
            .frame(width: 7, height: 44)
    }

    private var content: some View {
        VStack(spacing: 14) {
            Text("\(day.sekki.name)　\(day.koPhase)")
                .font(.mincho(12))
                .foregroundStyle(muted)
                .tracking(2)

            HStack(alignment: .top, spacing: 10) {
                VerticalText(text: day.ko.reading, size: 10, spacing: 1)
                    .foregroundStyle(muted)
                VerticalText(text: day.ko.name, size: 30, spacing: 4)
                    .foregroundStyle(ink)
            }
            .frame(minHeight: 150, alignment: .top)

            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(hex: day.ko.hex))
                    .frame(width: 16, height: 16)
                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(muted.opacity(0.4), lineWidth: 0.5))
                Text(day.ko.colorName).font(.mincho(13)).foregroundStyle(ink)
                Text(day.ko.colorReading).font(.mincho(10)).foregroundStyle(muted)
            }

            Text(day.ko.phrase)
                .font(.mincho(12))
                .foregroundStyle(ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle().fill(Color(hex: accents.accent)).frame(width: 32, height: 1)

            VStack(spacing: 3) {
                Text("次は \(day.nextKo.name)")
                Text(nextLine)
            }
            .font(.mincho(11))
            .foregroundStyle(muted)
        }
    }

    private var nextLine: String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.timeZone = .current
        f.dateFormat = "M月d日"
        let days = day.daysUntilNextKo
        let when = days == 1 ? "明日" : "あと \(days) 日"
        return "\(when)・\(f.string(from: day.koNext))から"
    }

    private var footer: some View {
        HStack {
            Button("season.json") { model.revealSeasonFile() }
                .help(model.lastWriteError ?? "他のアプリに渡す季節の色")
            if model.lastWriteError != nil {
                Text("書き出せません").foregroundStyle(Color(hex: 0x9C4A35))
            }
            Spacer()
            Button("終了") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        .buttonStyle(.plain)
        .font(.mincho(11))
        .foregroundStyle(muted)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

/// Japanese set top to bottom, one character per line, as on a scroll.
struct VerticalText: View {
    let text: String
    let size: CGFloat
    let spacing: CGFloat

    var body: some View {
        VStack(spacing: spacing) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                Text(String(ch)).font(.mincho(size))
            }
        }
    }
}

extension Font {
    static func mincho(_ size: CGFloat) -> Font {
        .custom("Hiragino Mincho ProN", size: size)
    }
}

extension Color {
    init(hex: UInt32) {
        let rgb = RGB(hex: hex)
        self.init(.sRGB, red: rgb.r, green: rgb.g, blue: rgb.b)
    }

    /// "#RRGGBB".
    init(hex: String) {
        self.init(hex: UInt32(hex.dropFirst(), radix: 16) ?? 0)
    }
}
