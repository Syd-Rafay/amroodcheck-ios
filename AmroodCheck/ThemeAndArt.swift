import SwiftUI

enum Theme {
    static let paper = Color(hex: 0xFCFAF1)
    static let pageBg = Color(hex: 0xF1F0E6)
    static let card = Color(hex: 0xF2F3E8)
    static let surfaceSoft = Color(hex: 0xE6ECDC)
    static let ink = Color(hex: 0x243D30)
    static let forest = Color(hex: 0x294E3A)
    static let muted = Color(hex: 0x576659)
    static let line = Color(hex: 0xDEDFD1)
    static let danger = Color(hex: 0x963D41)

    static let unripeBar = Color(hex: 0x71956C)
    static let unripeSoft = Color(hex: 0xDBE6D3)
    static let unripeInk = Color(hex: 0x365B3B)

    static let semiBar = Color(hex: 0xD2AA5D)
    static let semiSoft = Color(hex: 0xF0E6C7)
    static let semiInk = Color(hex: 0x725420)

    static let ripeBar = Color(hex: 0xDB8C7D)
    static let ripeSoft = Color(hex: 0xF4DDD3)
    static let ripeInk = Color(hex: 0x873F39)

    static func barColor(for stage: RipenessClass) -> Color {
        switch stage {
        case .unripe: return unripeBar
        case .semiRipe: return semiBar
        case .ripe: return ripeBar
        }
    }

    static func softColor(for stage: RipenessClass) -> Color {
        switch stage {
        case .unripe: return unripeSoft
        case .semiRipe: return semiSoft
        case .ripe: return ripeSoft
        }
    }

    static func inkColor(for stage: RipenessClass) -> Color {
        switch stage {
        case .unripe: return unripeInk
        case .semiRipe: return semiInk
        case .ripe: return ripeInk
        }
    }
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Smooth Figma Motion Helpers (Reduce Motion aware)

struct EnterTransitionModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(reduceMotion ? 1.0 : (appeared ? 1.0 : 0.0))
            .offset(y: reduceMotion ? 0 : (appeared ? 0 : 6))
            .onAppear {
                if reduceMotion {
                    appeared = true
                } else {
                    withAnimation(.easeOut(duration: 0.24)) {
                        appeared = true
                    }
                }
            }
    }
}

extension View {
    func smoothEnter() -> some View {
        modifier(EnterTransitionModifier())
    }
}

// MARK: - Botanical Guava Artwork & Slice Animation

struct GuavaSliceMark: View {
    var size: CGFloat = 28

    var body: some View {
        ZStack {
            Circle().fill(Color(hex: 0xE2E8D7))
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: 0x86A359), Color(hex: 0x294936)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(size * 0.14)
                Circle()
                    .fill(LinearGradient(colors: [Color(hex: 0xFFF6D9), Color(hex: 0xEDC892)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .padding(size * 0.21)
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: 0xD8685B), Color(hex: 0xF3AB8A)], center: .center, startRadius: 1, endRadius: size * 0.24))
                    .padding(size * 0.30)
            }
            .rotationEffect(.degrees(-11))
        }
        .frame(width: size, height: size)
    }
}

struct WholeGuavaArt: View {
    var size: CGFloat = 140

    var body: some View {
        ZStack {
            Path { p in
                p.move(to: CGPoint(x: size * 0.65, y: size * 0.22))
                p.addQuadCurve(to: CGPoint(x: size * 0.88, y: size * 0.08), control: CGPoint(x: size * 0.72, y: size * 0.09))
                p.addQuadCurve(to: CGPoint(x: size * 0.65, y: size * 0.22), control: CGPoint(x: size * 0.80, y: size * 0.24))
            }
            .fill(Color(hex: 0x4E774E))
            .overlay(
                Path { p in
                    p.move(to: CGPoint(x: size * 0.65, y: size * 0.22))
                    p.addQuadCurve(to: CGPoint(x: size * 0.88, y: size * 0.08), control: CGPoint(x: size * 0.72, y: size * 0.09))
                }
                .stroke(Color(hex: 0x2F513D), lineWidth: 1.2)
            )

            Ellipse()
                .fill(LinearGradient(colors: [Color(hex: 0xB7C481), Color(hex: 0x456445)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.44, height: size * 0.48)
                .overlay(Ellipse().stroke(Color(hex: 0x416045), lineWidth: 1.4))
                .offset(x: size * 0.22, y: -size * 0.14)
        }
        .frame(width: size, height: size)
    }
}

struct CutGuavaHalfArt: View {
    var size: CGFloat = 140
    var seedDriftOffset: CGFloat = 0
    var seedOpacity: Double = 1.0

    var body: some View {
        ZStack {
            Ellipse()
                .fill(LinearGradient(colors: [Color(hex: 0x86A359), Color(hex: 0x496C3F), Color(hex: 0x294936)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.68, height: size * 0.72)
                .overlay(Ellipse().stroke(Color(hex: 0x2C4C37), lineWidth: 1.5))

            Ellipse()
                .fill(LinearGradient(colors: [Color(hex: 0xFFF6D9), Color(hex: 0xF4E5B9), Color(hex: 0xEDC892)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: size * 0.58, height: size * 0.62)
                .overlay(Ellipse().stroke(Color(hex: 0xB1B171), lineWidth: 1.1))

            Ellipse()
                .fill(RadialGradient(colors: [Color(hex: 0xD8685B), Color(hex: 0xEA8C77), Color(hex: 0xF3AB8A)], center: .center, startRadius: 2, endRadius: size * 0.24))
                .frame(width: size * 0.36, height: size * 0.38)
                .overlay(Ellipse().stroke(Color(hex: 0xE39375), lineWidth: 0.8))

            ForEach(0..<10, id: \.self) { idx in
                let angle = Double(idx) * (2.0 * .pi / 10.0)
                let radius = size * (idx % 2 == 0 ? 0.11 : 0.06)
                Capsule()
                    .fill(Color(hex: 0xFCE4B4))
                    .frame(width: 2.2, height: 3.8)
                    .rotationEffect(.radians(angle))
                    .offset(x: CGFloat(cos(angle)) * radius, y: CGFloat(sin(angle)) * radius + seedDriftOffset)
                    .opacity(seedOpacity)
            }
        }
        .frame(width: size, height: size)
    }
}

struct GuavaCutIllustration: View {
    var showWholeBehind: Bool = true
    var size: CGFloat = 140

    var body: some View {
        ZStack {
            if showWholeBehind {
                WholeGuavaArt(size: size)
            }
            CutGuavaHalfArt(size: size)
                .offset(x: showWholeBehind ? -size * 0.06 : 0, y: showWholeBehind ? size * 0.06 : 0)
        }
        .frame(width: size, height: size)
    }
}

/// Recreates Figma's `.slice-animation` (`split-back`, `split-front`, `seed-drift`).
struct GuavaSliceAnimationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var splitActive = false

    var body: some View {
        ZStack {
            WholeGuavaArt(size: 136)
                .scaleEffect(reduceMotion ? 0.85 : (splitActive ? 0.80 : 0.87))
                .rotationEffect(.degrees(reduceMotion ? 0 : (splitActive ? 14 : -9)))
                .offset(x: reduceMotion ? 10 : (splitActive ? 21 : 0), y: reduceMotion ? -4 : (splitActive ? -9 : 0))

            CutGuavaHalfArt(
                size: 136,
                seedDriftOffset: reduceMotion ? 0 : (splitActive ? 0 : -7),
                seedOpacity: reduceMotion ? 1.0 : (splitActive ? 1.0 : 0.3)
            )
            .scaleEffect(reduceMotion ? 0.85 : (splitActive ? 0.81 : 0.85))
            .rotationEffect(.degrees(reduceMotion ? 0 : (splitActive ? -16 : -9)))
            .offset(x: reduceMotion ? -10 : (splitActive ? -27 : 0), y: reduceMotion ? 8 : (splitActive ? 21 : 0))
            .opacity(reduceMotion ? 1.0 : (splitActive ? 1.0 : 0.2))
        }
        .frame(width: 170, height: 150)
        .onAppear {
            if !reduceMotion {
                withAnimation(.timingCurve(0.2, 0.7, 0.3, 1.0, duration: 1.23)) {
                    splitActive = true
                }
            }
        }
    }
}

struct DottedGridBackground: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 14
            for x in stride(from: 7.0, to: size.width, by: step) {
                for y in stride(from: 7.0, to: size.height, by: step) {
                    let rect = CGRect(x: x, y: y, width: 1.5, height: 1.5)
                    context.fill(Path(ellipseIn: rect), with: .color(Color(hex: 0x8E9F80).opacity(0.45)))
                }
            }
        }
    }
}

struct ScanGuideBrackets: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let padX = w * 0.24
            let padY = h * 0.14
            let len: CGFloat = 20

            Path { p in
                p.move(to: CGPoint(x: padX, y: padY + len))
                p.addLine(to: CGPoint(x: padX, y: padY))
                p.addLine(to: CGPoint(x: padX + len, y: padY))

                p.move(to: CGPoint(x: w - padX - len, y: padY))
                p.addLine(to: CGPoint(x: w - padX, y: padY))
                p.addLine(to: CGPoint(x: w - padX, y: padY + len))

                p.move(to: CGPoint(x: padX, y: h - padY - len))
                p.addLine(to: CGPoint(x: padX, y: h - padY))
                p.addLine(to: CGPoint(x: padX + len, y: h - padY))

                p.move(to: CGPoint(x: w - padX - len, y: h - padY))
                p.addLine(to: CGPoint(x: w - padX, y: h - padY))
                p.addLine(to: CGPoint(x: w - padX, y: h - padY - len))
            }
            .stroke(Color(hex: 0x557661), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
        }
    }
}

// MARK: - Shared UI Components with Figma Micro-Animations

struct PrimaryPillButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var disabled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(Color(hex: 0xFFFAF0))
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(disabled ? Theme.muted.opacity(0.6) : (configuration.isPressed ? Color(hex: 0x365E46) : Theme.forest))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .scaleEffect(reduceMotion ? 1.0 : (configuration.isPressed ? 0.97 : 1.0))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.19), value: configuration.isPressed)
    }
}

struct SecondaryPillButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(Theme.ink)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(configuration.isPressed ? Color(hex: 0xE7EDDC) : Theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color(hex: 0xD7DFCF), lineWidth: 1))
            .scaleEffect(reduceMotion ? 1.0 : (configuration.isPressed ? 0.97 : 1.0))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.19), value: configuration.isPressed)
    }
}

struct StageBadge: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let stage: RipenessClass
    var compact: Bool = false
    var popOnAppear: Bool = false

    @State private var popped = false

    var body: some View {
        HStack(spacing: compact ? 5 : 7) {
            Text("\(stage.index)")
                .font(.system(size: compact ? 11 : 12, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.inkColor(for: stage))
                .frame(width: compact ? 18 : 22, height: compact ? 18 : 22)
                .background(Theme.paper.opacity(0.85))
                .clipShape(Circle())
            Text(stage.displayName)
                .font(.system(size: compact ? 12 : 14, weight: .semibold))
                .foregroundColor(Theme.inkColor(for: stage))
        }
        .padding(.horizontal, compact ? 9 : 12)
        .padding(.vertical, compact ? 4 : 6)
        .background(Theme.softColor(for: stage))
        .clipShape(Capsule())
        .scaleEffect((!popOnAppear || reduceMotion) ? 1.0 : (popped ? 1.0 : 0.25))
        .onAppear {
            if popOnAppear && !reduceMotion {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.62)) {
                    popped = true
                }
            } else {
                popped = true
            }
        }
    }
}

struct RipenessScaleView: View {
    let activeStage: RipenessClass

    var body: some View {
        HStack(spacing: 8) {
            ForEach(RipenessClass.allCases) { stage in
                VStack(spacing: 6) {
                    ZStack {
                        Capsule()
                            .fill(Theme.barColor(for: stage))
                            .frame(height: 5)
                        if activeStage == stage {
                            Circle()
                                .fill(Theme.inkColor(for: stage))
                                .frame(width: 12, height: 12)
                                .overlay(Circle().stroke(Theme.paper, lineWidth: 1.5))
                        }
                    }
                    .frame(height: 14)

                    Text("\(stage.index) · \(stage.displayName)")
                        .font(.system(size: 11, weight: activeStage == stage ? .bold : .medium))
                        .foregroundColor(activeStage == stage ? Theme.ink : Theme.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

struct ProbabilityBarsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let probabilities: [Double]
    @State private var measured = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PROBABILITIES")
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(1.0)
                .foregroundColor(Theme.muted)

            ForEach(RipenessClass.allCases) { stage in
                let p = stage.index < probabilities.count ? max(0.0, min(1.0, probabilities[stage.index])) : 0.0
                let pct = Int((p * 100.0).rounded())
                HStack(spacing: 10) {
                    Text(stage.displayName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.ink)
                        .frame(width: 72, alignment: .leading)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color(hex: 0xE6EAE0))
                            Capsule()
                                .fill(Theme.barColor(for: stage))
                                .frame(width: max(6, geo.size.width * CGFloat(p)))
                                .scaleEffect(x: (reduceMotion || measured) ? 1.0 : 0.0, y: 1.0, anchor: .leading)
                        }
                    }
                    .frame(height: 7)

                    Text("\(pct)%")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Theme.ink)
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
        .onAppear {
            if reduceMotion {
                measured = true
            } else {
                withAnimation(.easeOut(duration: 0.42)) {
                    measured = true
                }
            }
        }
    }
}

struct ScreenHeading: View {
    let title: String
    var onBack: (() -> Void)? = nil
    var trailingText: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.ink)
                        .frame(width: 36, height: 36)
                        .background(Theme.card)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Theme.line, lineWidth: 1))
                }
                .accessibilityLabel("Go back")
            }

            Text(title)
                .font(.system(size: 22, weight: .semibold, design: .serif))
                .foregroundColor(Theme.ink)

            Spacer()

            if let trailingText {
                HStack(spacing: 5) {
                    Circle().fill(Theme.unripeBar).frame(width: 6, height: 6)
                    Text(trailingText)
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundColor(Theme.unripeInk)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.unripeSoft)
                .clipShape(Capsule())
            }
        }
    }
}
