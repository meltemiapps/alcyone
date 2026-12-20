// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Meltemi Apps Ltd
import AlcyoneCore
import SwiftUI

extension Color {
    init(hex: UInt32) { self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255) }
    // Taken from the app icon: Aegean blues, the gold of the sun disc and the bird's amber.
    static let abyss = Color(hex: 0x071D38)
    static let aegean = Color(hex: 0x0F4470)
    static let lagoon = Color(hex: 0x1F7A9C)
    static let foam = Color(hex: 0xB9EAF2)
    static let sunGold = Color(hex: 0xF2CF85)
    static let amber = Color(hex: 0xE39A4B)
    static let soft = Color.white.opacity(0.84)
}

enum Aegean {
    static let gradient = LinearGradient(colors: [.lagoon, .aegean, .abyss], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let rim = LinearGradient(colors: [.white.opacity(0.65), .white.opacity(0.10), .foam.opacity(0.30), .sunGold.opacity(0.25), .white.opacity(0.35)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing)
}

/// Deep water with low winter sun in one corner. The light drifts slowly, and holds still with Reduce Motion, in Low Power Mode or behind another app.
struct AegeanBackground: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    private var still: Bool { reduceMotion || phase != .active || ProcessInfo.processInfo.isLowPowerModeEnabled || ProcessInfo.processInfo.arguments.contains("-uitest") }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 15, paused: still)) { context in
            let t = still ? 0 : context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 10_000)
            let a = Float(0.07 * sin(t / 7)), b = Float(0.07 * cos(t / 9))
            MeshGradient(width: 3, height: 3,
                         points: [[0, 0], [0.5, 0], [1, 0], [0, 0.45 + a], [0.52 + b, 0.42 + a], [1, 0.5 - b], [0, 1], [0.5, 1], [1, 1]],
                         colors: [.lagoon, .aegean, Color(hex: 0x8A6A45), Color(hex: 0x155C86), .aegean, Color(hex: 0x1B5A7E), .abyss, Color(hex: 0x0A2C50), .abyss])
        }
        .ignoresSafeArea().accessibilityHidden(true)
    }
}

/// A pane of glass. System Liquid Glass from version 26, a frosted material before that, plain deep blue when the person asks for less transparency.
struct GlassCard: ViewModifier {
    var padding: CGFloat = 16
    var radius: CGFloat = 26
    @Environment(\.accessibilityReduceTransparency) private var solid
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let inner = content.padding(padding).frame(maxWidth: .infinity, alignment: .leading)
        Group {
            if solid || contrast == .increased { inner.background(Color.abyss, in: shape) }
            else if #available(iOS 26, watchOS 26, *) { inner.glassEffect(.regular.tint(Color.abyss.opacity(0.5)), in: shape) }
            else { inner.background { shape.fill(.ultraThinMaterial).overlay { shape.fill(Color.abyss.opacity(0.45)) } } }
        }
        .overlay { shape.strokeBorder(Aegean.rim, lineWidth: 0.8).allowsHitTesting(false) }
    }
}

struct GlassButtonStyle: ButtonStyle {
    var prominent = false
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        let label = configuration.label.font(.headline).multilineTextAlignment(.center)
            .padding(.horizontal, 18).padding(.vertical, 12).frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(prominent ? Color.abyss : .white)
        Group {
            if #available(iOS 26, watchOS 26, *) { label.glassEffect(prominent ? .regular.tint(.sunGold).interactive() : .regular.interactive(), in: .capsule) }
            else { label.background(prominent ? AnyShapeStyle(Color.sunGold) : AnyShapeStyle(.ultraThinMaterial), in: .capsule).overlay { Capsule().strokeBorder(Aegean.rim, lineWidth: 0.8) } }
        }
        .opacity(configuration.isPressed ? 0.75 : isEnabled ? 1 : 0.5).contentShape(.capsule)
    }
}

extension View {
    func glassCard(padding: CGFloat = 16, radius: CGFloat = 26) -> some View { modifier(GlassCard(padding: padding, radius: radius)) }
}

/// The kingfisher in its glass pane, from the app icon, without the margin around the pane.
struct LogoView: View {
    var size: CGFloat = 40
    var body: some View {
        Image(size > 56 ? "Logo" : "LogoSmall").resizable().scaledToFill().scaleEffect(1.165).frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size * 0.2, style: .continuous)).accessibilityHidden(true)
    }
}

/// Fifteen beads, one for each Alcyone day, around a number. The solstice is the gold one at the top.
struct DayRing: View {
    let status: HalcyonStatus
    var body: some View {
        Canvas { g, size in
            let r = min(size.width, size.height) / 2, c = CGPoint(x: size.width / 2, y: size.height / 2), n = HalcyonWindow.length, bead = r * 0.085
            var today = 0
            if case .during(let d) = status { today = d }
            for i in 1...n {
                let a = Double(i - 8) / Double(n) * 2 * .pi, p = CGPoint(x: c.x + sin(a) * (r - bead * 1.7), y: c.y - cos(a) * (r - bead * 1.7))
                let s = i == today ? bead * 1.6 : i == 8 ? bead * 1.25 : bead
                let dot = Path(ellipseIn: CGRect(x: p.x - s, y: p.y - s, width: 2 * s, height: 2 * s))
                g.fill(dot, with: .color(i == 8 ? .sunGold : i <= today ? .foam : .white.opacity(0.28)))
                if i == today { g.stroke(dot, with: .color(.white), lineWidth: max(1, r * 0.025)) }
            }
        }
        .overlay {
            GeometryReader { geo in
                Text(verbatim: "\(Texts.number(status))").font(.system(size: geo.size.width * 0.38, weight: .semibold, design: .serif))
                    .minimumScaleFactor(0.5).lineLimit(1).frame(width: geo.size.width * 0.62).position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement().accessibilityLabel(Texts.headline(status))
    }
}

/// The calm score, 0 to 100, as an arc.
struct ScoreArc: View {
    let score: HalcyonScore
    var body: some View {
        ZStack {
            Circle().trim(from: 0, to: 0.75).stroke(.white.opacity(0.2), style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(135))
            Circle().trim(from: 0, to: 0.75 * Double(score.total) / 100).stroke(LinearGradient(colors: [.foam, .sunGold], startPoint: .leading, endPoint: .trailing),
                                                                             style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(135))
            Text(verbatim: "\(score.total)").font(.system(.title, design: .serif).weight(.semibold)).minimumScaleFactor(0.5)
        }
        .padding(4).accessibilityElement().accessibilityLabel(L("Calm score")).accessibilityValue(Text(verbatim: "\(score.total)"))
    }
}
