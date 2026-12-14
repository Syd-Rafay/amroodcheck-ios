import SwiftUI

enum HistoryRoute: Hashable {
    case detail(ScanRecord)
    case heatmap(ScanRecord)
}

struct HistoryView: View {
    @EnvironmentObject private var history: HistoryStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var selectedTab: AppTab

    enum FilterOption: String, CaseIterable, Identifiable {
        case all = "All"
        case unripe = "Unripe"
        case semiRipe = "Semi-ripe"
        case ripe = "Ripe"
        var id: String { rawValue }
    }

    @State private var filter: FilterOption = .all
    @State private var path = NavigationPath()

    private var filteredRecords: [ScanRecord] {
        switch filter {
        case .all: return history.records
        case .unripe: return history.records.filter { $0.predicted == .unripe }
        case .semiRipe: return history.records.filter { $0.predicted == .semiRipe }
        case .ripe: return history.records.filter { $0.predicted == .ripe }
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text("History")
                        .font(.system(size: 28, weight: .semibold, design: .serif))
                        .foregroundColor(Theme.ink)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(FilterOption.allCases) { item in
                                Button {
                                    if reduceMotion {
                                        filter = item
                                    } else {
                                        withAnimation(.easeOut(duration: 0.2)) { filter = item }
                                    }
                                } label: {
                                    Text(item.rawValue)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(filter == item ? .white : Theme.ink)
                                        .padding(.horizontal, 14)
                                        .frame(minHeight: 36)
                                        .background(filter == item ? Theme.forest : Theme.card)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
                                }
                            }
                        }
                    }

                    if filteredRecords.isEmpty {
                        VStack(spacing: 12) {
                            Spacer(minLength: 24)
                            ZStack {
                                Circle()
                                    .fill(Color(hex: 0xE6ECDC))
                                    .frame(width: 96, height: 96)
                                GuavaCutIllustration(showWholeBehind: false, size: 68)
                            }
                            Text(history.records.isEmpty ? "No saved scans yet." : "No matching scans.")
                                .font(.system(size: 24, weight: .medium, design: .serif))
                                .foregroundColor(Theme.ink)
                            Text(
                                history.records.isEmpty
                                    ? "Save a result to find it here across app restarts."
                                    : "Try a different ripeness filter."
                            )
                            .font(.system(size: 13))
                            .foregroundColor(Theme.muted)
                            .multilineTextAlignment(.center)

                            Button {
                                if history.records.isEmpty {
                                    selectedTab = .scan
                                } else {
                                    filter = .all
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(history.records.isEmpty ? "Go to Scan" : "Clear filter")
                                    Image(systemName: "arrow.right")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Theme.ink)
                                .padding(.horizontal, 20)
                                .frame(minHeight: 44)
                                .background(Theme.card)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
                            }
                            Spacer(minLength: 24)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(filteredRecords) { record in
                                Button {
                                    path.append(HistoryRoute.detail(record))
                                } label: {
                                    HStack(spacing: 12) {
                                        if let thumb = history.image(named: record.originalImageFilename) {
                                            Image(uiImage: thumb)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 60, height: 60)
                                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            StageBadge(stage: record.predicted, compact: true)
                                            Text("\(record.effectiveModel.rawValue) · \(Int((record.confidence * 100).rounded()))% · WB \(record.whiteBalance ? "On" : "Off")")
                                                .font(.system(size: 11))
                                                .foregroundColor(Theme.muted)
                                            Text(record.date.formatted(date: .abbreviated, time: .shortened))
                                                .font(.system(size: 11))
                                                .foregroundColor(Theme.muted)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(Theme.muted)
                                    }
                                    .padding(10)
                                    .background(Theme.card)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.line, lineWidth: 1))
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .background(Theme.paper.ignoresSafeArea())
            .navigationBarHidden(true)
            .smoothEnter()
            .navigationDestination(for: HistoryRoute.self) { route in
                switch route {
                case .detail(let record):
                    ResultDetailView(
                        record: record,
                        isFromHistory: true,
                        onSeeWhy: { path.append(HistoryRoute.heatmap(record)) },
                        onDelete: {
                            history.delete(record)
                            path = NavigationPath()
                        }
                    )
                case .heatmap(let record):
                    HeatmapScreenView(record: record)
                }
            }
        }
    }
}
