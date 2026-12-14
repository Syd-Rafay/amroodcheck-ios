import PhotosUI
import SwiftUI

enum ScanRoute: Hashable {
    case review
    case analysing
    case result(ScanRecord)
    case heatmap(ScanRecord)
}

enum HeatmapViewMode: String, CaseIterable, Identifiable {
    case original = "Original"
    case heatmap = "Heatmap"
    case overlay = "Overlay"
    var id: String { rawValue }
}

struct ScanFlowView: View {
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @AppStorage("amroodcheck_model") private var selectedModelRaw: String = ClassifierModel.cnn.rawValue
    @AppStorage("amroodcheck_white_balance") private var whiteBalance: Bool = false

    private var selectedModel: ClassifierModel {
        ClassifierModel(rawValue: selectedModelRaw) ?? .cnn
    }

    @Binding var selectedTab: AppTab
    var onOpenSettings: () -> Void

    @State private var path = NavigationPath()
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showingCamera = false
    @State private var cameraAlertMessage: String?

    @State private var capturedImage: UIImage?
    @State private var capturedJPEG: Data?

    // Test set mode: true stage is chosen and locked BEFORE analysing.
    @State private var testSetMode = false
    @State private var testMetadata = TestSetMetadata()
    @State private var lockedTestMetadata: TestSetMetadata?

    @State private var analysisError: String?

    private let classifier = OnDeviceClassifier()

    var body: some View {
        NavigationStack(path: $path) {
            scanScreen
                .navigationDestination(for: ScanRoute.self) { route in
                    switch route {
                    case .review:
                        reviewScreen
                    case .analysing:
                        analysingScreen
                    case .result(let record):
                        ResultDetailView(record: record, isFromHistory: false) {
                            path.append(ScanRoute.heatmap(record))
                        }
                    case .heatmap(let record):
                        HeatmapScreenView(record: record)
                    }
                }
        }
        .sheet(isPresented: $showingCamera) {
            CameraImagePicker(
                onImagePicked: { image in
                    showingCamera = false
                    loadCapturedImage(image)
                },
                onCancel: {
                    showingCamera = false
                }
            )
            .ignoresSafeArea()
        }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        loadCapturedImage(uiImage)
                        selectedPhotoItem = nil
                    }
                } else {
                    await MainActor.run {
                        selectedPhotoItem = nil
                        cameraAlertMessage = "Could not load the selected photo."
                    }
                }
            }
        }
        .alert("Notice", isPresented: Binding(
            get: { cameraAlertMessage != nil },
            set: { if !$0 { cameraAlertMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(cameraAlertMessage ?? "")
        }
    }

    private func loadCapturedImage(_ image: UIImage) {
        capturedImage = image
        capturedJPEG = image.normalizedJPEGData(compressionQuality: 0.92)
        analysisError = nil
        lockedTestMetadata = nil
        path = NavigationPath()
        path.append(ScanRoute.review)
    }

    private var scanScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    HStack(spacing: 7) {
                        GuavaSliceMark(size: 26)
                        Text("AmroodCheck")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundColor(Theme.ink)
                    }
                    Spacer()
                    Button {
                        onOpenSettings()
                    } label: {
                        HStack(spacing: 5) {
                            Circle().fill(Theme.unripeBar).frame(width: 6, height: 6)
                            Text("ON-DEVICE")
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

                VStack(alignment: .leading, spacing: 3) {
                    Text("CUT OPEN / SCAN")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.0)
                        .foregroundColor(Theme.muted)
                    Text("Check a guava.")
                        .font(.system(size: 30, weight: .medium, design: .serif))
                        .foregroundColor(Theme.ink)
                    Text("Fit one guava inside the guide.")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.muted)
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(hex: 0xE6ECDC))
                    DottedGridBackground()
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    Circle()
                        .fill(Theme.paper)
                        .frame(width: 142, height: 146)
                        .overlay(
                            Circle()
                                .stroke(Color(hex: 0x62866A), style: StrokeStyle(lineWidth: 1.6, dash: [5, 6]))
                        )

                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .light))
                        .foregroundColor(Color(hex: 0x76947B))

                    ScanGuideBrackets()
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)

                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            HStack(spacing: 5) {
                                Image(systemName: "scope")
                                    .font(.system(size: 11, weight: .medium))
                                Text("GUAVA GUIDE")
                                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                    .tracking(0.8)
                            }
                            .foregroundColor(Theme.muted)
                            .padding(.trailing, 14)
                            .padding(.bottom, 10)
                        }
                    }
                }
                .frame(height: 196)
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(hex: 0xD3DACB), lineWidth: 1))

                // Model selector (100% offline on iPhone)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("MODEL (OFFLINE ON IPHONE)")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(Theme.muted)
                        Spacer()
                        Text("WB: \(whiteBalance ? "On" : "Off")")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(Theme.muted)
                    }
                    Picker("Model", selection: $selectedModelRaw) {
                        Text("MobileNetV2").tag(ClassifierModel.cnn.rawValue)
                        Text("SVM").tag(ClassifierModel.svm.rawValue)
                        Text("Random Forest").tag(ClassifierModel.forest.rawValue)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(10)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))

                VStack(spacing: 10) {
                    Button {
                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            showingCamera = true
                        } else {
                            cameraAlertMessage = "No camera is available on this device or simulator. Use 'Choose from library' instead."
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "camera")
                                .font(.system(size: 17, weight: .semibold))
                            Text("Take photo")
                        }
                    }
                    .buttonStyle(PrimaryPillButtonStyle())

                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        HStack(spacing: 8) {
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(size: 17, weight: .medium))
                            Text("Choose from library")
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color(hex: 0xD7DFCF), lineWidth: 1))
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationBarHidden(true)
        .smoothEnter()
    }

    private var reviewScreen: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenHeading(title: "Review photo") {
                    path = NavigationPath()
                }

                if let img = capturedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Look good?")
                        .font(.system(size: 20, weight: .semibold, design: .serif))
                        .foregroundColor(Theme.ink)
                    Text("Check that the whole guava is visible on a plain light background.")
                        .font(.system(size: 13))
                        .foregroundColor(Theme.muted)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Toggle(isOn: $testSetMode) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Test set mode")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.ink)
                            Text("Enter and lock the true stage before analysing (saved on iPhone).")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.muted)
                        }
                    }
                    .tint(Theme.forest)

                    if testSetMode {
                        testSetForm
                    }
                }
                .padding(12)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))

                let canAnalyse = !testSetMode || testMetadata.isValid

                VStack(spacing: 8) {
                    Button {
                        lockedTestMetadata = testSetMode ? testMetadata : nil
                        analysisError = nil
                        path.append(ScanRoute.analysing)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "viewfinder")
                                .font(.system(size: 16, weight: .semibold))
                            Text(testSetMode ? "Lock stage & Analyse" : "Analyse")
                        }
                    }
                    .buttonStyle(PrimaryPillButtonStyle(disabled: !canAnalyse))
                    .disabled(!canAnalyse)

                    Button {
                        path = NavigationPath()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "camera")
                            Text("Retake")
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

    private var testSetForm: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("TRUE STAGE (LOCKED BEFORE PREDICTION)")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(Theme.muted)
                Picker("True stage", selection: $testMetadata.trueStage) {
                    Text("Unripe (U)").tag(RipenessClass.unripe)
                    Text("Semi-ripe (S)").tag(RipenessClass.semiRipe)
                    Text("Ripe (R)").tag(RipenessClass.ripe)
                }
                .pickerStyle(.segmented)
            }

            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("INITIALS")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.muted)
                    TextField("AK", text: $testMetadata.initials)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .padding(8)
                        .background(Theme.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("GUAVA #")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.muted)
                    TextField("1", text: $testMetadata.guavaNumber)
                        .keyboardType(.numberPad)
                        .padding(8)
                        .background(Theme.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text("VIEW #")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(Theme.muted)
                    TextField("01", text: $testMetadata.viewNumber)
                        .keyboardType(.numberPad)
                        .padding(8)
                        .background(Theme.paper)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
                }
            }

            Text("Filename: \(testMetadata.previewFilename)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(testMetadata.isValid ? Theme.unripeInk : Color(hex: 0x79453B))
        }
    }

    private var analysingScreen: some View {
        VStack(spacing: 16) {
            Spacer()
            if let err = analysisError {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundColor(Theme.danger)
                Text("Could not analyse")
                    .font(.system(size: 24, weight: .semibold, design: .serif))
                    .foregroundColor(Theme.ink)
                Text(err)
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)

                VStack(spacing: 8) {
                    Button("Retry") {
                        analysisError = nil
                        Task { await performOnDeviceAnalysis() }
                    }
                    .buttonStyle(PrimaryPillButtonStyle())

                    Button("Back to Review") {
                        if !path.isEmpty { path.removeLast() }
                    }
                    .buttonStyle(SecondaryPillButtonStyle())
                }
                .padding(.horizontal, 24)
            } else {
                GuavaSliceAnimationView()

                HStack(spacing: 6) {
                    Circle().fill(Theme.unripeBar).frame(width: 6, height: 6)
                    Text("\(selectedModel.rawValue.uppercased()) · WB \(whiteBalance ? "ON" : "OFF")")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.muted)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.unripeSoft)
                .clipShape(Capsule())

                Text("Cutting it open…")
                    .font(.system(size: 26, weight: .medium, design: .serif))
                    .foregroundColor(Theme.ink)
                Text("Running \(selectedModel.rawValue) locally on your iPhone.")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.muted)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.paper.ignoresSafeArea())
        .navigationBarHidden(true)
        .smoothEnter()
        .task {
            if analysisError == nil {
                await performOnDeviceAnalysis()
            }
        }
    }

    private func performOnDeviceAnalysis() async {
        guard let img = capturedImage, let jpegData = capturedJPEG else {
            await MainActor.run {
                analysisError = "No image data available to analyse."
            }
            return
        }

        let delayNs: UInt64 = reduceMotion ? 350_000_000 : 1_330_000_000
        let modelToUse = selectedModel
        let wb = whiteBalance
        let lockedTS = lockedTestMetadata

        do {
            async let sleepTask: () = Task.sleep(nanoseconds: delayNs)
            let pred = try await Task.detached(priority: .userInitiated) {
                try self.classifier.predict(image: img, modelChoice: modelToUse, whiteBalance: wb)
            }.value
            _ = try? await sleepTask

            var savedLocalPath: String? = nil
            if let ts = lockedTS {
                let url = try history.saveTestSetPhoto(jpegData: jpegData, filename: ts.previewFilename)
                savedLocalPath = "AmroodCheckTestSet/\(url.lastPathComponent)"
            }

            let record = history.createTemporaryRecord(
                originalJPEG: jpegData,
                modelInputPNG: pred.modelInputPNG,
                heatmapPNG: pred.heatmapPNG,
                overlayPNG: pred.overlayPNG,
                predicted: pred.predicted,
                probabilities: pred.probabilities,
                confidence: pred.confidence,
                whiteBalance: pred.whiteBalance,
                modelChoice: pred.modelChoice,
                lockedTrueStage: lockedTS?.trueStage,
                testSetFilename: lockedTS?.previewFilename,
                savedServerPath: savedLocalPath
            )

            await MainActor.run {
                if !path.isEmpty { path.removeLast() }
                path.append(ScanRoute.result(record))
            }
        } catch {
            await MainActor.run {
                analysisError = error.localizedDescription
            }
        }
    }
}

// MARK: - Result & History Detail View

struct ResultDetailView: View {
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.dismiss) private var dismiss

    let record: ScanRecord
    let isFromHistory: Bool
    var onSeeWhy: () -> Void
    var onDelete: (() -> Void)? = nil

    @State private var confirmDelete = false

    private var isSaved: Bool { history.contains(record) }
    private var hasGradCAM: Bool {
        record.effectiveModel == .cnn && record.heatmapFilename != nil && record.overlayFilename != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenHeading(title: isFromHistory ? "Saved scan" : "Ripeness result") {
                    dismiss()
                }

                if let uiImage = history.image(named: record.originalImageFilename) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .frame(height: 185)
                        .background(Theme.card)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))
                }

                HStack {
                    StageBadge(stage: record.predicted, popOnAppear: !isFromHistory)
                    Spacer()
                    Text("\(record.effectiveModel.rawValue) · WB \(record.whiteBalance ? "On" : "Off")")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(Theme.muted)
                }

                RipenessScaleView(activeStage: record.predicted)

                Divider().background(Theme.line)

                ProbabilityBarsView(probabilities: record.probabilities)

                Text("On-device inference · softmax confidence is not calibrated.")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.muted)

                if let trueStage = record.lockedTrueStage {
                    let correct = (trueStage == record.predicted)
                    HStack(spacing: 8) {
                        Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(correct ? Theme.unripeInk : Theme.danger)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Locked true stage: \(trueStage.displayName) (\(correct ? "Match" : "Mismatch"))")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(Theme.ink)
                            if let path = record.savedServerPath ?? record.testSetFilename {
                                Text("Saved test file: \(path)")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(Theme.muted)
                            }
                        }
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(correct ? Theme.unripeSoft : Color(hex: 0xF4E4DA))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                if isFromHistory {
                    if hasGradCAM, let overName = record.overlayFilename {
                        Button {
                            onSeeWhy()
                        } label: {
                            HStack {
                                if let overlay = history.image(named: overName) {
                                    Image(uiImage: overlay)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 44, height: 44)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Grad-CAM heatmap")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Theme.ink)
                                    Text("View explanation")
                                        .font(.system(size: 11))
                                        .foregroundColor(Theme.muted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(Theme.muted)
                            }
                            .padding(10)
                            .background(Theme.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))
                        }
                    } else {
                        Text("Grad-CAM is available for MobileNetV2 only.")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.muted)
                    }

                    if confirmDelete {
                        VStack(spacing: 8) {
                            Text("Delete this saved scan?")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Theme.ink)
                            HStack(spacing: 10) {
                                Button("Cancel") { confirmDelete = false }
                                    .buttonStyle(SecondaryPillButtonStyle())
                                Button("Delete scan") { onDelete?() }
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity, minHeight: 50)
                                    .background(Theme.danger)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                    } else {
                        Button {
                            confirmDelete = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "trash")
                                Text("Delete scan")
                            }
                            .foregroundColor(Theme.danger)
                        }
                        .buttonStyle(SecondaryPillButtonStyle())
                    }
                } else {
                    HStack(spacing: 10) {
                        if hasGradCAM {
                            Button {
                                onSeeWhy()
                            } label: {
                                HStack(spacing: 6) {
                                    Text("See why")
                                    Image(systemName: "arrow.right")
                                }
                            }
                            .buttonStyle(SecondaryPillButtonStyle())
                        }

                        Button {
                            history.saveToHistory(record)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "checkmark")
                                Text(isSaved ? "Saved" : "Save")
                            }
                        }
                        .buttonStyle(PrimaryPillButtonStyle(disabled: isSaved))
                        .disabled(isSaved)
                    }

                    if !hasGradCAM {
                        Text("Grad-CAM is available for MobileNetV2 CNN only (disabled for \(record.effectiveModel.rawValue)).")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.muted)
                    }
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

// MARK: - Heatmap ("See why") Screen

struct HeatmapScreenView: View {
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let record: ScanRecord

    @State private var mode: HeatmapViewMode = .overlay
    @State private var opacityPercent: Double = 65.0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ScreenHeading(title: "See why", onBack: { dismiss() }, trailingText: "GRAD-CAM")

                ZStack {
                    Theme.card
                    if mode == .original, let inputImg = history.image(named: record.modelInputFilename) {
                        Image(uiImage: inputImg).resizable().scaledToFit()
                    } else if mode == .heatmap, let heatName = record.heatmapFilename, let heatImg = history.image(named: heatName) {
                        Image(uiImage: heatImg).resizable().scaledToFit()
                    } else if let inputImg = history.image(named: record.modelInputFilename),
                              let heatName = record.heatmapFilename,
                              let heatImg = history.image(named: heatName) {
                        Image(uiImage: inputImg).resizable().scaledToFit()
                        Image(uiImage: heatImg).resizable().scaledToFit().opacity(opacityPercent / 100.0)
                    } else if let overName = record.overlayFilename, let overlayImg = history.image(named: overName) {
                        Image(uiImage: overlayImg).resizable().scaledToFit()
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))
                .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: mode)

                HStack(spacing: 4) {
                    ForEach(HeatmapViewMode.allCases) { item in
                        Button {
                            if reduceMotion {
                                mode = item
                            } else {
                                withAnimation(.easeOut(duration: 0.2)) { mode = item }
                            }
                        } label: {
                            Text(item.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(mode == item ? .white : Theme.ink)
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .background(mode == item ? Theme.forest : Color.clear)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
                .padding(4)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Overlay opacity")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.ink)
                        Spacer()
                        Text("\(Int(opacityPercent.rounded()))%")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Theme.ink)
                    }
                    Slider(value: $opacityPercent, in: 0...100, step: 1) { _ in
                        mode = .overlay
                    }
                    .tint(Theme.forest)
                }

                HStack(spacing: 8) {
                    Text("Less influence").font(.system(size: 11)).foregroundColor(Theme.muted)
                    LinearGradient(colors: [Color(hex: 0x3B5BDB), Color(hex: 0xE3B21C), Color(hex: 0xC93B3B)],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(height: 6)
                        .clipShape(Capsule())
                    Text("More influence").font(.system(size: 11)).foregroundColor(Theme.muted)
                }

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle").font(.system(size: 16)).foregroundColor(Theme.muted)
                    Text("Highlights regions that influenced the score. It does not prove the result is right.")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.line, lineWidth: 1))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .background(Theme.paper.ignoresSafeArea())
        .navigationBarHidden(true)
        .smoothEnter()
    }
}
