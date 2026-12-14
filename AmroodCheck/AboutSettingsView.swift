import SwiftUI

enum AboutRoute: Hashable {
    case settings
}

struct AboutSettingsView: View {
    @AppStorage("amroodcheck_model") private var selectedModelRaw: String = ClassifierModel.cnn.rawValue
    @AppStorage("amroodcheck_white_balance") private var whiteBalance: Bool = false

    @Binding var openSettingsTrigger: Bool
    var onReplayWalkthrough: () -> Void

    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("About")
                            .font(.system(size: 28, weight: .semibold, design: .serif))
                            .foregroundColor(Theme.ink)
                        Spacer()
                        Button {
                            path.append(AboutRoute.settings)
                        } label: {
                            Image(systemName: "gearshape")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(Theme.ink)
                                .frame(width: 40, height: 40)
                                .background(Theme.card)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Theme.line, lineWidth: 1))
                        }
                        .accessibilityLabel("Settings")
                    }

                    VStack(spacing: 8) {
                        GuavaCutIllustration(showWholeBehind: true, size: 112)
                        Text("THE CUT OPEN EDITION")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .tracking(1.0)
                            .foregroundColor(Theme.muted)
                        Text("Know your guava.")
                            .font(.system(size: 24, weight: .medium, design: .serif))
                            .foregroundColor(Theme.ink)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.surfaceSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))

                    Text("AmroodCheck runs MobileNetV2 + Grad-CAM, SVM, and Random Forest 100% locally on your iPhone — completely independent of your Mac.")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.muted)

                    VStack(spacing: 8) {
                        ForEach(RipenessClass.allCases) { stage in
                            HStack(spacing: 12) {
                                Text("\(stage.index)")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(Theme.inkColor(for: stage))
                                    .frame(width: 28, height: 28)
                                    .background(Theme.softColor(for: stage))
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(stage.displayName)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Theme.ink)
                                    Text(stage.stageNote)
                                        .font(.system(size: 12))
                                        .foregroundColor(Theme.muted)
                                }
                                Spacer()
                            }
                            .padding(10)
                            .background(Theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.line, lineWidth: 1))
                        }
                    }

                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(Theme.unripeInk)
                        Text("On-device Core ML & baseline models are bundled locally. Works offline with no Mac server.")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.unripeSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    Text("Dataset: 150 user-collected guava photos (50 unripe, 50 semi-ripe, 50 ripe).")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.muted)

                    Button {
                        path.append(AboutRoute.settings)
                    } label: {
                        HStack {
                            Image(systemName: "gearshape")
                            Text("Settings")
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 13))
                        }
                    }
                    .buttonStyle(SecondaryPillButtonStyle())
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationBarHidden(true)
            .smoothEnter()
            .navigationDestination(for: AboutRoute.self) { _ in
                settingsScreen
            }
            .onChange(of: openSettingsTrigger) { trigger in
                if trigger {
                    path = NavigationPath()
                    path.append(AboutRoute.settings)
                    openSettingsTrigger = false
                }
            }
        }
    }

    private var settingsScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ScreenHeading(title: "Settings") {
                    if !path.isEmpty { path.removeLast() }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("OFFLINE ENGINE")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.0)
                        .foregroundColor(Theme.muted)

                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Theme.unripeInk)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("On-device Core ML & baselines active")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Theme.ink)
                            Text("Runs locally on your iPhone. Both WB-Off and WB-On models are bundled.")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.muted)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.line, lineWidth: 1))
                }

                Divider().background(Theme.line)

                VStack(alignment: .leading, spacing: 8) {
                    Text("DEFAULT MODEL")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.0)
                        .foregroundColor(Theme.muted)

                    Picker("Default model", selection: $selectedModelRaw) {
                        Text("MobileNetV2").tag(ClassifierModel.cnn.rawValue)
                        Text("SVM").tag(ClassifierModel.svm.rawValue)
                        Text("Random Forest").tag(ClassifierModel.forest.rawValue)
                    }
                    .pickerStyle(.segmented)

                    Text("Grad-CAM ('See why') is available for MobileNetV2 only.")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.muted)
                }

                Divider().background(Theme.line)

                VStack(alignment: .leading, spacing: 8) {
                    Text("CAPTURE")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.0)
                        .foregroundColor(Theme.muted)

                    Toggle(isOn: $whiteBalance) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("White balance")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(Theme.ink)
                            Text("Scale RGB channels using border paper pixels (default: Off).")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.muted)
                        }
                    }
                    .tint(Theme.forest)
                }

                Divider().background(Theme.line)

                VStack(alignment: .leading, spacing: 8) {
                    Text("WALKTHROUGH")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.0)
                        .foregroundColor(Theme.muted)

                    Button {
                        onReplayWalkthrough()
                    } label: {
                        HStack {
                            Image(systemName: "clock.arrow.circlepath")
                            Text("Replay walkthrough")
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 13))
                        }
                    }
                    .buttonStyle(SecondaryPillButtonStyle())
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationBarHidden(true)
        .smoothEnter()
    }
}
