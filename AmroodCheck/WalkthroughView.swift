import SwiftUI

private struct WalkthroughStep {
    let label: String
    let title: String
    let note: String
}

private let walkthroughSteps: [WalkthroughStep] = [
    WalkthroughStep(
        label: "THE SETUP",
        title: "Start with a\nclean slate.",
        note: "Place one guava on a sheet of white paper for a clean, even background."
    ),
    WalkthroughStep(
        label: "THE PHOTO",
        title: "Get the shot.",
        note: "Take a photo or choose one from your library. Keep the whole guava in frame."
    ),
    WalkthroughStep(
        label: "THE RESULT",
        title: "See what’s ripe.",
        note: "Get instant on-device classification and explore the Grad-CAM heatmap — no Mac required."
    ),
]

struct WalkthroughView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var slide: Int = 0
    let onFinish: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                HStack(spacing: 7) {
                    GuavaSliceMark(size: 26)
                    Text("AmroodCheck")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Theme.ink)
                }
                Spacer()
                Button("Skip") {
                    onFinish()
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Theme.muted)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Theme.card)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color(hex: 0xDCE1D3), lineWidth: 1))
            }

            TabView(selection: $slide) {
                ForEach(0..<walkthroughSteps.count, id: \.self) { index in
                    let step = walkthroughSteps[index]
                    VStack(alignment: .leading, spacing: 14) {
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Color(hex: 0xE6ECDC))
                                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Theme.line, lineWidth: 1))

                            VStack {
                                HStack {
                                    Text("0\(index + 1) / \(step.label)")
                                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                        .tracking(0.8)
                                        .foregroundColor(Theme.muted)
                                    Spacer()
                                    Text("FIG. 0\(index + 1)")
                                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                        .foregroundColor(Theme.muted)
                                }
                                Spacer()
                                ZStack {
                                    if index == 0 {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Theme.paper)
                                            .frame(width: 170, height: 115)
                                            .rotationEffect(.degrees(-6))
                                            .shadow(color: Theme.ink.opacity(0.08), radius: 6, y: 4)
                                    }
                                    GuavaCutIllustration(showWholeBehind: true, size: 136)
                                    if index == 1 {
                                        ScanGuideBrackets()
                                            .frame(width: 210, height: 148)
                                    }
                                    if index == 2 {
                                        Circle()
                                            .stroke(Color(hex: 0xA53D43), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                                            .frame(width: 96, height: 84)
                                            .offset(x: -6, y: 8)
                                    }
                                }
                                .scaleEffect(reduceMotion ? 1.0 : (slide == index ? 1.0 : 0.96))
                                .opacity(reduceMotion ? 1.0 : (slide == index ? 1.0 : 0.55))
                                .animation(reduceMotion ? nil : .easeOut(duration: 0.29), value: slide)
                                Spacer()
                            }
                            .padding(14)
                        }
                        .frame(height: 245)

                        VStack(alignment: .leading, spacing: 8) {
                            Text(step.title)
                                .font(.system(size: 28, weight: .medium, design: .serif))
                                .foregroundColor(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(step.note)
                                .font(.system(size: 14))
                                .foregroundColor(Theme.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.26), value: slide)

            HStack {
                HStack(spacing: 6) {
                    ForEach(0..<walkthroughSteps.count, id: \.self) { i in
                        Button {
                            if reduceMotion {
                                slide = i
                            } else {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                    slide = i
                                }
                            }
                        } label: {
                            Capsule()
                                .fill(slide == i ? Theme.forest : Color(hex: 0xD3DACB))
                                .frame(width: slide == i ? 22 : 8, height: 6)
                                .animation(reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.8), value: slide)
                        }
                        .accessibilityLabel("Page \(i + 1)")
                    }
                }
                Spacer()
                Text("0\(slide + 1) / 03")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(Theme.muted)
            }

            Button {
                if slide < walkthroughSteps.count - 1 {
                    if reduceMotion {
                        slide += 1
                    } else {
                        withAnimation(.easeOut(duration: 0.28)) {
                            slide += 1
                        }
                    }
                } else {
                    onFinish()
                }
            } label: {
                HStack(spacing: 8) {
                    Text(slide == walkthroughSteps.count - 1 ? "Get started" : "Next")
                    Image(systemName: "arrow.right")
                        .font(.system(size: 15, weight: .semibold))
                }
            }
            .buttonStyle(PrimaryPillButtonStyle())
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Theme.paper.ignoresSafeArea())
        .smoothEnter()
    }
}
