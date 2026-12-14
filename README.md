# AmroodCheck (iOS 16)

Standalone offline iPhone 8 (iOS 16.0+, portrait) SwiftUI app for 3-stage guava ripeness classification (`0 Unripe`, `1 Semi-ripe`, `2 Ripe`).

## Features
- **100% On-Device Inference (No Mac Required)**:
  - `AmroodCheckCNN.mlpackage` / `AmroodCheckCNN_WB.mlpackage` — Core ML MobileNetV2 with exact 7x7 -> 224x224 Grad-CAM (`See why`).
  - `AmroodCheckBaselines.json` — RBF SVM & Random Forest on 13 foreground color features.
- **UI & Workflow**:
  - 3-slide swipeable walkthrough, Scan guide, Review with locked-before-analysis Test Set Mode, Reduce-Motion-aware guava slice animation, Result with calibrated-disclaimer probability bars, interactive Heatmap opacity slider, persistent History across restarts, and About/Settings.

## Build & Run in Xcode
1. Open `AmroodCheck.xcodeproj` in Xcode.
2. Select target **AmroodCheck** -> **Signing & Capabilities** -> select your Apple Team (`com.amroodcheck.app`).
3. Connect an iPhone 8 (iOS 16+) or choose a simulator and press **Run (`Cmd+R`)**.
