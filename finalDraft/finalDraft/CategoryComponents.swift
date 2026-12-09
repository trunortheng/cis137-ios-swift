import SwiftUI

struct TestHeuristicRowView: View {
    let item: TestHeuristic
    var showPlatformBadge: Bool = true

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            RoundedRectangle(cornerRadius: 3)
                .fill(severityColor(item.severity))
                .frame(width: 4, height: 44)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(item.id)
                        .font(.caption.monospaced().weight(.bold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    if showPlatformBadge {
                        Text(item.platform)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.16))
                            .foregroundStyle(Color.accentColor)
                            .clipShape(Capsule())
                            .lineLimit(1)
                    }

                    Text(item.severity.rawValue)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(severityColor(item.severity))
                        .lineLimit(1)
                }

                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 6) {
                if item.isSaved {
                    Image(systemName: "bookmark.fill")
                        .font(.caption)
                        .foregroundStyle(Color.accentColor)
                }

                if item.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(.green)
                }

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .fixedSize()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func severityColor(_ severity: SeverityLevel) -> Color {
        switch severity {
        case .critical: return .red
        case .high: return .orange
        case .medium: return .yellow
        case .low: return .green
        }
    }
}

struct TestHeuristicDetailView: View {
    let heuristic: TestHeuristic
    @ObservedObject var viewModel: BreakItViewModel
    var siblings: [TestHeuristic] = []

    @State private var currentID: String

    init(heuristic: TestHeuristic, viewModel: BreakItViewModel, siblings: [TestHeuristic] = []) {
        self.heuristic = heuristic
        self.viewModel = viewModel
        self.siblings = siblings
        _currentID = State(initialValue: heuristic.id)
    }

    private var activeList: [TestHeuristic] {
        siblings.isEmpty ? viewModel.allTestCases : siblings
    }

    private var currentIndex: Int? {
        activeList.firstIndex(where: { $0.id == currentID })
    }

    private var liveHeuristic: TestHeuristic {
        viewModel.allTestCases.first(where: { $0.id == currentID }) ?? heuristic
    }

    var body: some View {
        VStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(liveHeuristic.id)
                        .font(.footnote.monospaced().bold())
                        .foregroundStyle(Color.accentColor)

                    Text(liveHeuristic.severity.rawValue.uppercased())
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(severityBadgeColor(liveHeuristic.severity).opacity(0.2))
                        .foregroundStyle(severityBadgeColor(liveHeuristic.severity))
                        .clipShape(Capsule())

                    Spacer()

                    if liveHeuristic.isReleaseBlocker {
                        Label("Blocker", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.red)
                    } else if liveHeuristic.isCompleted {
                        Label("Passed", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.green)
                    }
                }

                Text(liveHeuristic.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(3)
                    .minimumScaleFactor(0.9)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            HStack(spacing: 8) {
                compactTag(icon: "iphone", text: "\(liveHeuristic.platform) • \(liveHeuristic.domain)")
                compactTag(icon: "shield.lefthalf.filled", text: "Risk \(liveHeuristic.calculateRiskScore())/8")
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("How to Break It", systemImage: "bolt.shield.fill")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.orange)
                    Spacer()
                    Text(liveHeuristic.tier)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 7) {
                    ForEach(Array(liveHeuristic.breakSteps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 9) {
                            Text("\(index + 1)")
                                .font(.caption.monospacedDigit().bold())
                                .foregroundStyle(.white)
                                .frame(width: 20, height: 20)
                                .background(Color.orange.opacity(0.85))
                                .clipShape(Circle())

                            Text(step)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                                .lineLimit(4)
                                .minimumScaleFactor(0.88)
                        }
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 6) {
                Label("Expected Behavior", systemImage: "checkmark.shield.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.green)

                Text(liveHeuristic.expectedBehavior)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(4)
                    .minimumScaleFactor(0.88)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Button {
                    goPrevious()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 42, height: 42)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .disabled((currentIndex ?? 0) <= 0)

                Button {
                    viewModel.toggleSaved(for: liveHeuristic)
                } label: {
                    Label(
                        liveHeuristic.isSaved ? "Saved" : "Save",
                        systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
                    )
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                Button {
                    viewModel.toggleCompletion(for: liveHeuristic)
                } label: {
                    Label(
                        liveHeuristic.isCompleted ? "Passed" : "Pass",
                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
                    )
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .background(liveHeuristic.isCompleted ? Color.green.opacity(0.22) : Color.accentColor.opacity(0.2))
                    .foregroundStyle(liveHeuristic.isCompleted ? .green : Color.accentColor)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)

                Button {
                    goNext()
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.bold))
                        .frame(width: 42, height: 42)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .disabled((currentIndex ?? activeList.count - 1) >= activeList.count - 1)
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 74)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(positionTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var positionTitle: String {
        if let idx = currentIndex, !activeList.isEmpty {
            return "\(idx + 1) of \(activeList.count)"
        }
        return liveHeuristic.id
    }

    private func goPrevious() {
        guard let idx = currentIndex, idx > 0 else { return }
        withAnimation(.snappy(duration: 0.18)) {
            currentID = activeList[idx - 1].id
        }
    }

    private func goNext() {
        guard let idx = currentIndex, idx + 1 < activeList.count else { return }
        withAnimation(.snappy(duration: 0.18)) {
            currentID = activeList[idx + 1].id
        }
    }

    private func compactTag(icon: String, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(text)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func severityBadgeColor(_ severity: SeverityLevel) -> Color {
        switch severity {
        case .critical: return .red
        case .high: return .orange
        case .medium: return .yellow
        case .low: return .green
        }
    }
}

struct AppInfoSheetView: View {
    @ObservedObject var viewModel: BreakItViewModel
    var onReplaySplash: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var showResetPassedConfirm = false
    @State private var showResetPlanConfirm = false

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    private var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        Image("homelogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Break It!")
                                .font(.headline)
                            Text("Version \(appVersion) (Build \(buildNumber))")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                            Text("QA & Security Heuristic Suite")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)

                    LabeledContent("Library Coverage", value: "\(viewModel.allTestCases.count) Test Cases")
                    LabeledContent("Platforms", value: "Mobile (\(viewModel.mobileCases.count)) • Web (\(viewModel.webCases.count))")
                    LabeledContent("Release Run Progress", value: "\(viewModel.completedCases.count) Passed • \(viewModel.savedCases.count) Saved")
                } header: {
                    Text("About")
                }

                Section {
                    DisclosureGroup("What is Break It! built for?") {
                        Text("Break It! helps software engineers and QA teams stress-test mobile and web applications against high-risk edge cases, security flaws, and boundary conditions before releasing to users.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }

                    DisclosureGroup("How do I build a Release Run test plan?") {
                        Text("Tap Save on any individual test case, or bookmark an entire category or platform from the Mobile and Web tabs. Saved cases stay persisted locally on your device inside the Run tab.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }

                    DisclosureGroup("How is the Risk Score calculated?") {
                        Text("Each test case combines its severity weight (Low 1 to Critical 4) with a surface multiplier (2x for Mobile and Web user-facing flows) to produce a score out of 8.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }

                    DisclosureGroup("Which industry standards are used?") {
                        Text("Test heuristics are structured around ISTQB test-design techniques (Boundary Value Analysis, Equivalence Partitioning, State Transition) and OWASP Mobile & Web Security Verification standards.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }
                } header: {
                    Text("Frequently Asked Questions")
                }

                Section {
                    ShareLink(
                        item: viewModel.generateReleaseRunReport(),
                        subject: Text("Break It! Release Run Report")
                    ) {
                        Label("Export Release Run Report", systemImage: "square.and.arrow.up")
                    }

                    Button {
                        dismiss()
                        onReplaySplash()
                    } label: {
                        Label("Replay Launch Screen", systemImage: "sparkles")
                    }

                    Button(role: .destructive) {
                        showResetPassedConfirm = true
                    } label: {
                        Label("Reset All Passed Statuses", systemImage: "arrow.counterclockwise")
                    }
                    .disabled(viewModel.completedCases.isEmpty)

                    Button(role: .destructive) {
                        showResetPlanConfirm = true
                    } label: {
                        Label("Clear Saved Release Run", systemImage: "trash")
                    }
                    .disabled(viewModel.savedCases.isEmpty)
                } header: {
                    Text("Workspace & Data")
                }

                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Privacy & Offline Storage")
                            .font(.subheadline.weight(.semibold))
                        Text("All test cases, bookmarks, and pass statuses are stored locally on your device via UserDefaults. No telemetry, account sign-in, or external tracking is used.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Standards & Legal Notice")
                            .font(.subheadline.weight(.semibold))
                        Text("Designed for authorized QA verification, pre-release auditing, and educational software engineering workflows. © 2026 Break It! QA Utilities.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                } header: {
                    Text("Privacy & Legal")
                }
            }
            .navigationTitle("App Info & FAQ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .confirmationDialog("Reset all passed test cases?", isPresented: $showResetPassedConfirm, titleVisibility: .visible) {
                Button("Reset Passed (\(viewModel.completedCases.count))", role: .destructive) {
                    viewModel.resetAllCompletions()
                }
                Button("Cancel", role: .cancel) {}
            }
            .confirmationDialog("Remove all saved cases from Release Run?", isPresented: $showResetPlanConfirm, titleVisibility: .visible) {
                Button("Clear Release Run (\(viewModel.savedCases.count))", role: .destructive) {
                    viewModel.setSavedForPlatform("Saved", saved: false)
                }
                Button("Cancel", role: .cancel) {}
            }
        }
        .preferredColorScheme(.dark)
    }
}




//import SwiftUI
//
//struct TestHeuristicRowView: View {
//    let item: TestHeuristic
//    var showPlatformBadge: Bool = true
//
//    var body: some View {
//        HStack(alignment: .center, spacing: 12) {
//            RoundedRectangle(cornerRadius: 3)
//                .fill(severityColor(item.severity))
//                .frame(width: 4, height: 44)
//
//            VStack(alignment: .leading, spacing: 5) {
//                HStack(spacing: 6) {
//                    Text(item.id)
//                        .font(.caption.monospaced().weight(.bold))
//                        .foregroundStyle(.secondary)
//                        .lineLimit(1)
//
//                    if showPlatformBadge {
//                        Text(item.platform)
//                            .font(.caption2.weight(.semibold))
//                            .padding(.horizontal, 7)
//                            .padding(.vertical, 2)
//                            .background(Color.accentColor.opacity(0.16))
//                            .foregroundStyle(Color.accentColor)
//                            .clipShape(Capsule())
//                            .lineLimit(1)
//                    }
//
//                    Text(item.severity.rawValue)
//                        .font(.caption2.weight(.bold))
//                        .foregroundStyle(severityColor(item.severity))
//                        .lineLimit(1)
//                }
//
//                Text(item.title)
//                    .font(.subheadline.weight(.semibold))
//                    .foregroundStyle(.primary)
//                    .lineLimit(2)
//                    .multilineTextAlignment(.leading)
//                    .fixedSize(horizontal: false, vertical: true)
//            }
//            .frame(maxWidth: .infinity, alignment: .leading)
//
//            HStack(spacing: 6) {
//                if item.isSaved {
//                    Image(systemName: "bookmark.fill")
//                        .font(.caption)
//                        .foregroundStyle(Color.accentColor)
//                }
//
//                if item.isCompleted {
//                    Image(systemName: "checkmark.circle.fill")
//                        .font(.subheadline)
//                        .foregroundStyle(.green)
//                }
//
//                Image(systemName: "chevron.right")
//                    .font(.caption.weight(.semibold))
//                    .foregroundStyle(.tertiary)
//            }
//            .fixedSize()
//        }
//        .padding(.horizontal, 12)
//        .padding(.vertical, 11)
//        .background(Color(.secondarySystemGroupedBackground))
//        .clipShape(RoundedRectangle(cornerRadius: 12))
//    }
//
//    private func severityColor(_ severity: SeverityLevel) -> Color {
//        switch severity {
//        case .critical: return .red
//        case .high: return .orange
//        case .medium: return .yellow
//        case .low: return .green
//        }
//    }
//}
//
//struct TestHeuristicDetailView: View {
//    let heuristic: TestHeuristic
//    @ObservedObject var viewModel: BreakItViewModel
//    var siblings: [TestHeuristic] = []
//
//    @State private var currentID: String
//
//    init(heuristic: TestHeuristic, viewModel: BreakItViewModel, siblings: [TestHeuristic] = []) {
//        self.heuristic = heuristic
//        self.viewModel = viewModel
//        self.siblings = siblings
//        _currentID = State(initialValue: heuristic.id)
//    }
//
//    private var activeList: [TestHeuristic] {
//        siblings.isEmpty ? viewModel.allTestCases : siblings
//    }
//
//    private var currentIndex: Int? {
//        activeList.firstIndex(where: { $0.id == currentID })
//    }
//
//    private var liveHeuristic: TestHeuristic {
//        viewModel.allTestCases.first(where: { $0.id == currentID }) ?? heuristic
//    }
//
//    var body: some View {
//        VStack(spacing: 10) {
//            VStack(alignment: .leading, spacing: 6) {
//                HStack(spacing: 8) {
//                    Text(liveHeuristic.id)
//                        .font(.footnote.monospaced().bold())
//                        .foregroundStyle(Color.accentColor)
//
//                    Text(liveHeuristic.severity.rawValue.uppercased())
//                        .font(.caption.weight(.bold))
//                        .padding(.horizontal, 8)
//                        .padding(.vertical, 2)
//                        .background(severityBadgeColor(liveHeuristic.severity).opacity(0.2))
//                        .foregroundStyle(severityBadgeColor(liveHeuristic.severity))
//                        .clipShape(Capsule())
//
//                    Spacer()
//
//                    if liveHeuristic.isReleaseBlocker {
//                        Label("Blocker", systemImage: "exclamationmark.triangle.fill")
//                            .font(.caption.weight(.bold))
//                            .foregroundStyle(.red)
//                    } else if liveHeuristic.isCompleted {
//                        Label("Passed", systemImage: "checkmark.seal.fill")
//                            .font(.caption.weight(.bold))
//                            .foregroundStyle(.green)
//                    }
//                }
//
//                Text(liveHeuristic.title)
//                    .font(.headline)
//                    .foregroundStyle(.primary)
//                    .lineLimit(3)
//                    .minimumScaleFactor(0.9)
//            }
//            .padding(12)
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .background(Color(.secondarySystemGroupedBackground))
//            .clipShape(RoundedRectangle(cornerRadius: 12))
//
//            HStack(spacing: 8) {
//                compactTag(icon: "iphone", text: "\(liveHeuristic.platform) • \(liveHeuristic.domain)")
//                compactTag(icon: "shield.lefthalf.filled", text: "Risk \(liveHeuristic.calculateRiskScore())/8")
//            }
//
//            VStack(alignment: .leading, spacing: 8) {
//                HStack {
//                    Label("How to Break It", systemImage: "bolt.shield.fill")
//                        .font(.subheadline.weight(.bold))
//                        .foregroundStyle(.orange)
//                    Spacer()
//                    Text(liveHeuristic.tier)
//                        .font(.caption.weight(.medium))
//                        .foregroundStyle(.secondary)
//                }
//
//                VStack(alignment: .leading, spacing: 7) {
//                    ForEach(Array(liveHeuristic.breakSteps.enumerated()), id: \.offset) { index, step in
//                        HStack(alignment: .top, spacing: 9) {
//                            Text("\(index + 1)")
//                                .font(.caption.monospacedDigit().bold())
//                                .foregroundStyle(.white)
//                                .frame(width: 20, height: 20)
//                                .background(Color.orange.opacity(0.85))
//                                .clipShape(Circle())
//
//                            Text(step)
//                                .font(.subheadline)
//                                .foregroundStyle(.primary)
//                                .fixedSize(horizontal: false, vertical: true)
//                                .lineLimit(4)
//                                .minimumScaleFactor(0.88)
//                        }
//                    }
//                }
//            }
//            .padding(12)
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .background(Color(.secondarySystemGroupedBackground))
//            .clipShape(RoundedRectangle(cornerRadius: 12))
//
//            VStack(alignment: .leading, spacing: 6) {
//                Label("Expected Behavior", systemImage: "checkmark.shield.fill")
//                    .font(.subheadline.weight(.bold))
//                    .foregroundStyle(.green)
//
//                Text(liveHeuristic.expectedBehavior)
//                    .font(.subheadline)
//                    .foregroundStyle(.primary)
//                    .fixedSize(horizontal: false, vertical: true)
//                    .lineLimit(4)
//                    .minimumScaleFactor(0.88)
//            }
//            .padding(12)
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .background(Color(.secondarySystemGroupedBackground))
//            .clipShape(RoundedRectangle(cornerRadius: 12))
//
//            Spacer(minLength: 0)
//
//            HStack(spacing: 8) {
//                Button {
//                    goPrevious()
//                } label: {
//                    Image(systemName: "chevron.left")
//                        .font(.subheadline.weight(.bold))
//                        .frame(width: 42, height: 42)
//                        .background(Color(.secondarySystemGroupedBackground))
//                        .clipShape(RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//                .disabled((currentIndex ?? 0) <= 0)
//
//                Button {
//                    viewModel.toggleSaved(for: liveHeuristic)
//                } label: {
//                    Label(
//                        liveHeuristic.isSaved ? "Saved" : "Save",
//                        systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
//                    )
//                    .font(.subheadline.weight(.semibold))
//                    .frame(maxWidth: .infinity, minHeight: 42)
//                    .background(Color(.secondarySystemGroupedBackground))
//                    .clipShape(RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//
//                Button {
//                    viewModel.toggleCompletion(for: liveHeuristic)
//                } label: {
//                    Label(
//                        liveHeuristic.isCompleted ? "Passed" : "Pass",
//                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
//                    )
//                    .font(.subheadline.weight(.semibold))
//                    .frame(maxWidth: .infinity, minHeight: 42)
//                    .background(liveHeuristic.isCompleted ? Color.green.opacity(0.22) : Color.accentColor.opacity(0.2))
//                    .foregroundStyle(liveHeuristic.isCompleted ? .green : Color.accentColor)
//                    .clipShape(RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//
//                Button {
//                    goNext()
//                } label: {
//                    Image(systemName: "chevron.right")
//                        .font(.subheadline.weight(.bold))
//                        .frame(width: 42, height: 42)
//                        .background(Color(.secondarySystemGroupedBackground))
//                        .clipShape(RoundedRectangle(cornerRadius: 10))
//                }
//                .buttonStyle(.plain)
//                .disabled((currentIndex ?? activeList.count - 1) >= activeList.count - 1)
//            }
//        }
//        .padding(.horizontal, 14)
//        .padding(.top, 8)
//        .padding(.bottom, 74)
//        .background(Color(.systemGroupedBackground))
//        .navigationTitle(positionTitle)
//        .navigationBarTitleDisplayMode(.inline)
//    }
//
//    private var positionTitle: String {
//        if let idx = currentIndex, !activeList.isEmpty {
//            return "\(idx + 1) of \(activeList.count)"
//        }
//        return liveHeuristic.id
//    }
//
//    private func goPrevious() {
//        guard let idx = currentIndex, idx > 0 else { return }
//        withAnimation(.snappy(duration: 0.18)) {
//            currentID = activeList[idx - 1].id
//        }
//    }
//
//    private func goNext() {
//        guard let idx = currentIndex, idx + 1 < activeList.count else { return }
//        withAnimation(.snappy(duration: 0.18)) {
//            currentID = activeList[idx + 1].id
//        }
//    }
//
//    private func compactTag(icon: String, text: String) -> some View {
//        HStack(spacing: 6) {
//            Image(systemName: icon)
//                .font(.caption.weight(.semibold))
//                .foregroundStyle(.secondary)
//            Text(text)
//                .font(.caption.weight(.semibold))
//                .lineLimit(1)
//        }
//        .padding(.horizontal, 10)
//        .padding(.vertical, 7)
//        .frame(maxWidth: .infinity, alignment: .leading)
//        .background(Color(.secondarySystemGroupedBackground))
//        .clipShape(RoundedRectangle(cornerRadius: 8))
//    }
//
//    private func severityBadgeColor(_ severity: SeverityLevel) -> Color {
//        switch severity {
//        case .critical: return .red
//        case .high: return .orange
//        case .medium: return .yellow
//        case .low: return .green
//        }
//    }
//}
//
//// MARK: - App Info, Version, FAQ & Professional Controls Sheet
//
//struct AppInfoSheetView: View {
//    @ObservedObject var viewModel: BreakItViewModel
//    var onReplaySplash: () -> Void
//    @Environment(\.dismiss) private var dismiss
//
//    @State private var showResetPassedConfirm = false
//    @State private var showResetPlanConfirm = false
//
//    private var appVersion: String {
//        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
//    }
//
//    private var buildNumber: String {
//        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
//    }
//
//    var body: some View {
//        NavigationStack {
//            List {
//                // App Identity & Version Header
//                Section {
//                    HStack(spacing: 14) {
//                        Image("homelogo")
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: 56, height: 56)
//                            .clipShape(RoundedRectangle(cornerRadius: 12))
//
//                        VStack(alignment: .leading, spacing: 4) {
//                            Text("Break It!")
//                                .font(.headline)
//                            Text("Version \(appVersion) (Build \(buildNumber))")
//                                .font(.caption.monospacedDigit())
//                                .foregroundStyle(.secondary)
//                            Text("QA & Security Heuristic Suite")
//                                .font(.caption2)
//                                .foregroundStyle(.secondary)
//                        }
//                    }
//                    .padding(.vertical, 4)
//
//                    LabeledContent("Library Coverage", value: "\(viewModel.allTestCases.count) Test Cases")
//                    LabeledContent("Platforms", value: "Mobile (\(viewModel.mobileCases.count)) • Web (\(viewModel.webCases.count))")
//                    LabeledContent("Release Run Progress", value: "\(viewModel.completedCases.count) Passed • \(viewModel.savedCases.count) Saved")
//                } header: {
//                    Text("About")
//                }
//
//                // Interactive FAQ
//                Section {
//                    DisclosureGroup("What is Break It! built for?") {
//                        Text("Break It! helps software engineers and QA teams stress-test mobile and web applications against high-risk edge cases, security flaws, and boundary conditions before releasing to millions of users.")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                            .padding(.top, 4)
//                    }
//
//                    DisclosureGroup("How do I build a Release Run test plan?") {
//                        Text("Tap the bookmark icon on any individual test case, or bookmark an entire category or platform from the Mobile and Web tabs. Saved cases stay persisted locally on your device inside the Run tab.")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                            .padding(.top, 4)
//                    }
//
//                    DisclosureGroup("How is the Risk Score calculated?") {
//                        Text("Each test case combines its severity weight (Low 1 to Critical 4) with a multi-surface scale multiplier (2x for Mobile and Web user-facing flows) to produce a score out of 8.")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                            .padding(.top, 4)
//                    }
//
//                    DisclosureGroup("Which industry standards are used?") {
//                        Text("Test heuristics are structured around ISTQB test-design techniques (Boundary Value Analysis, Equivalence Partitioning, State Transition) and OWASP Mobile & Web Security Verification standards.")
//                            .font(.subheadline)
//                            .foregroundStyle(.secondary)
//                            .padding(.top, 4)
//                    }
//                } header: {
//                    Text("Frequently Asked Questions")
//                }
//
//                // Export & Data Management
//                Section {
//                    ShareLink(
//                        item: viewModel.generateReleaseRunReport(),
//                        subject: Text("Break It! Release Run Report")
//                    ) {
//                        Label("Export Release Run Report", systemImage: "square.and.arrow.up")
//                    }
//
//                    Button {
//                        dismiss()
//                        onReplaySplash()
//                    } label: {
//                        Label("Replay Launch Screen", systemImage: "sparkles")
//                    }
//
//                    Button(role: .destructive) {
//                        showResetPassedConfirm = true
//                    } label: {
//                        Label("Reset All Passed Statuses", systemImage: "arrow.counterclockwise")
//                    }
//                    .disabled(viewModel.completedCases.isEmpty)
//
//                    Button(role: .destructive) {
//                        showResetPlanConfirm = true
//                    } label: {
//                        Label("Clear Saved Release Run", systemImage: "trash")
//                    }
//                    .disabled(viewModel.savedCases.isEmpty)
//                } header: {
//                    Text("Workspace & Data")
//                }
//
//                // Privacy, Standards & Credits
//                Section {
//                    VStack(alignment: .leading, spacing: 6) {
//                        Text("Privacy & Offline Storage")
//                            .font(.subheadline.weight(.semibold))
//                        Text("All test cases, bookmarks, and pass statuses are stored locally on your device. No telemetry, account sign-in, or external tracking is used.")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                    }
//                    .padding(.vertical, 2)
//
//                    VStack(alignment: .leading, spacing: 6) {
//                        Text("Standards & Legal Notice")
//                            .font(.subheadline.weight(.semibold))
//                        Text("Designed for authorized QA verification, pre-release auditing, and educational software engineering workflows. © 2026 Break It! QA Utilities.")
//                            .font(.caption)
//                            .foregroundStyle(.secondary)
//                    }
//                    .padding(.vertical, 2)
//                } header: {
//                    Text("Privacy & Legal")
//                }
//            }
//            .navigationTitle("App Info & FAQ")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .topBarTrailing) {
//                    Button("Done") {
//                        dismiss()
//                    }
//                    .fontWeight(.semibold)
//                }
//            }
//            .confirmationDialog("Reset all passed test cases?", isPresented: $showResetPassedConfirm, titleVisibility: .visible) {
//                Button("Reset Passed (\(viewModel.completedCases.count))", role: .destructive) {
//                    viewModel.resetAllCompletions()
//                }
//                Button("Cancel", role: .cancel) {}
//            }
//            .confirmationDialog("Remove all saved cases from Release Run?", isPresented: $showResetPlanConfirm, titleVisibility: .visible) {
//                Button("Clear Release Run (\(viewModel.savedCases.count))", role: .destructive) {
//                    viewModel.setSavedForPlatform("Saved", saved: false)
//                }
//                Button("Cancel", role: .cancel) {}
//            }
//        }
//        .preferredColorScheme(.dark)
//    }
//}
//
//
//
//
//
////import SwiftUI
////
////struct TestHeuristicRowView: View {
////    let item: TestHeuristic
////    var showPlatformBadge: Bool = true
////
////    var body: some View {
////        HStack(alignment: .center, spacing: 12) {
////            RoundedRectangle(cornerRadius: 3)
////                .fill(severityColor(item.severity))
////                .frame(width: 4, height: 44)
////
////            VStack(alignment: .leading, spacing: 5) {
////                HStack(spacing: 6) {
////                    Text(item.id)
////                        .font(.caption.monospaced().weight(.bold))
////                        .foregroundStyle(.secondary)
////                        .lineLimit(1)
////
////                    if showPlatformBadge {
////                        Text(item.platform)
////                            .font(.caption2.weight(.semibold))
////                            .padding(.horizontal, 7)
////                            .padding(.vertical, 2)
////                            .background(Color.accentColor.opacity(0.16))
////                            .foregroundStyle(Color.accentColor)
////                            .clipShape(Capsule())
////                            .lineLimit(1)
////                    }
////
////                    Text(item.severity.rawValue)
////                        .font(.caption2.weight(.bold))
////                        .foregroundStyle(severityColor(item.severity))
////                        .lineLimit(1)
////                }
////
////                Text(item.title)
////                    .font(.subheadline.weight(.semibold))
////                    .foregroundStyle(.primary)
////                    .lineLimit(2)
////                    .multilineTextAlignment(.leading)
////                    .fixedSize(horizontal: false, vertical: true)
////            }
////            .frame(maxWidth: .infinity, alignment: .leading)
////
////            HStack(spacing: 6) {
////                if item.isSaved {
////                    Image(systemName: "bookmark.fill")
////                        .font(.caption)
////                        .foregroundStyle(Color.accentColor)
////                }
////
////                if item.isCompleted {
////                    Image(systemName: "checkmark.circle.fill")
////                        .font(.subheadline)
////                        .foregroundStyle(.green)
////                }
////
////                Image(systemName: "chevron.right")
////                    .font(.caption.weight(.semibold))
////                    .foregroundStyle(.tertiary)
////            }
////            .fixedSize()
////        }
////        .padding(.horizontal, 12)
////        .padding(.vertical, 11)
////        .background(Color(.secondarySystemGroupedBackground))
////        .clipShape(RoundedRectangle(cornerRadius: 12))
////    }
////
////    private func severityColor(_ severity: SeverityLevel) -> Color {
////        switch severity {
////        case .critical: return .red
////        case .high: return .orange
////        case .medium: return .yellow
////        case .low: return .green
////        }
////    }
////}
////
////struct TestHeuristicDetailView: View {
////    let heuristic: TestHeuristic
////    @ObservedObject var viewModel: BreakItViewModel
////    var siblings: [TestHeuristic] = []
////
////    @State private var currentID: String
////
////    init(heuristic: TestHeuristic, viewModel: BreakItViewModel, siblings: [TestHeuristic] = []) {
////        self.heuristic = heuristic
////        self.viewModel = viewModel
////        self.siblings = siblings
////        _currentID = State(initialValue: heuristic.id)
////    }
////
////    private var activeList: [TestHeuristic] {
////        siblings.isEmpty ? viewModel.allTestCases : siblings
////    }
////
////    private var currentIndex: Int? {
////        activeList.firstIndex(where: { $0.id == currentID })
////    }
////
////    private var liveHeuristic: TestHeuristic {
////        viewModel.allTestCases.first(where: { $0.id == currentID }) ?? heuristic
////    }
////
////    var body: some View {
////        VStack(spacing: 10) {
////            VStack(alignment: .leading, spacing: 6) {
////                HStack(spacing: 8) {
////                    Text(liveHeuristic.id)
////                        .font(.footnote.monospaced().bold())
////                        .foregroundStyle(Color.accentColor)
////
////                    Text(liveHeuristic.severity.rawValue.uppercased())
////                        .font(.caption.weight(.bold))
////                        .padding(.horizontal, 8)
////                        .padding(.vertical, 2)
////                        .background(severityBadgeColor(liveHeuristic.severity).opacity(0.2))
////                        .foregroundStyle(severityBadgeColor(liveHeuristic.severity))
////                        .clipShape(Capsule())
////
////                    Spacer()
////
////                    if liveHeuristic.isReleaseBlocker {
////                        Label("Blocker", systemImage: "exclamationmark.triangle.fill")
////                            .font(.caption.weight(.bold))
////                            .foregroundStyle(.red)
////                    } else if liveHeuristic.isCompleted {
////                        Label("Passed", systemImage: "checkmark.seal.fill")
////                            .font(.caption.weight(.bold))
////                            .foregroundStyle(.green)
////                    }
////                }
////
////                Text(liveHeuristic.title)
////                    .font(.headline)
////                    .foregroundStyle(.primary)
////                    .lineLimit(3)
////                    .minimumScaleFactor(0.9)
////            }
////            .padding(12)
////            .frame(maxWidth: .infinity, alignment: .leading)
////            .background(Color(.secondarySystemGroupedBackground))
////            .clipShape(RoundedRectangle(cornerRadius: 12))
////
////            HStack(spacing: 8) {
////                compactTag(icon: "iphone", text: "\(liveHeuristic.platform) • \(liveHeuristic.domain)")
////                compactTag(icon: "shield.lefthalf.filled", text: "Risk \(liveHeuristic.calculateRiskScore())/8")
////            }
////
////            VStack(alignment: .leading, spacing: 8) {
////                HStack {
////                    Label("How to Break It", systemImage: "bolt.shield.fill")
////                        .font(.subheadline.weight(.bold))
////                        .foregroundStyle(.orange)
////                    Spacer()
////                    Text(liveHeuristic.tier)
////                        .font(.caption.weight(.medium))
////                        .foregroundStyle(.secondary)
////                }
////
////                VStack(alignment: .leading, spacing: 7) {
////                    ForEach(Array(liveHeuristic.breakSteps.enumerated()), id: \.offset) { index, step in
////                        HStack(alignment: .top, spacing: 9) {
////                            Text("\(index + 1)")
////                                .font(.caption.monospacedDigit().bold())
////                                .foregroundStyle(.white)
////                                .frame(width: 20, height: 20)
////                                .background(Color.orange.opacity(0.85))
////                                .clipShape(Circle())
////
////                            Text(step)
////                                .font(.subheadline)
////                                .foregroundStyle(.primary)
////                                .fixedSize(horizontal: false, vertical: true)
////                                .lineLimit(4)
////                                .minimumScaleFactor(0.88)
////                        }
////                    }
////                }
////            }
////            .padding(12)
////            .frame(maxWidth: .infinity, alignment: .leading)
////            .background(Color(.secondarySystemGroupedBackground))
////            .clipShape(RoundedRectangle(cornerRadius: 12))
////
////            VStack(alignment: .leading, spacing: 6) {
////                Label("Expected Behavior", systemImage: "checkmark.shield.fill")
////                    .font(.subheadline.weight(.bold))
////                    .foregroundStyle(.green)
////
////                Text(liveHeuristic.expectedBehavior)
////                    .font(.subheadline)
////                    .foregroundStyle(.primary)
////                    .fixedSize(horizontal: false, vertical: true)
////                    .lineLimit(4)
////                    .minimumScaleFactor(0.88)
////            }
////            .padding(12)
////            .frame(maxWidth: .infinity, alignment: .leading)
////            .background(Color(.secondarySystemGroupedBackground))
////            .clipShape(RoundedRectangle(cornerRadius: 12))
////
////            Spacer(minLength: 0)
////
////            HStack(spacing: 8) {
////                Button {
////                    goPrevious()
////                } label: {
////                    Image(systemName: "chevron.left")
////                        .font(.subheadline.weight(.bold))
////                        .frame(width: 42, height: 42)
////                        .background(Color(.secondarySystemGroupedBackground))
////                        .clipShape(RoundedRectangle(cornerRadius: 10))
////                }
////                .buttonStyle(.plain)
////                .disabled((currentIndex ?? 0) <= 0)
////
////                Button {
////                    viewModel.toggleSaved(for: liveHeuristic)
////                } label: {
////                    Label(
////                        liveHeuristic.isSaved ? "Saved" : "Save",
////                        systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
////                    )
////                    .font(.subheadline.weight(.semibold))
////                    .frame(maxWidth: .infinity, minHeight: 42)
////                    .background(Color(.secondarySystemGroupedBackground))
////                    .clipShape(RoundedRectangle(cornerRadius: 10))
////                }
////                .buttonStyle(.plain)
////
////                Button {
////                    viewModel.toggleCompletion(for: liveHeuristic)
////                } label: {
////                    Label(
////                        liveHeuristic.isCompleted ? "Passed" : "Pass",
////                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
////                    )
////                    .font(.subheadline.weight(.semibold))
////                    .frame(maxWidth: .infinity, minHeight: 42)
////                    .background(liveHeuristic.isCompleted ? Color.green.opacity(0.22) : Color.accentColor.opacity(0.2))
////                    .foregroundStyle(liveHeuristic.isCompleted ? .green : Color.accentColor)
////                    .clipShape(RoundedRectangle(cornerRadius: 10))
////                }
////                .buttonStyle(.plain)
////
////                Button {
////                    goNext()
////                } label: {
////                    Image(systemName: "chevron.right")
////                        .font(.subheadline.weight(.bold))
////                        .frame(width: 42, height: 42)
////                        .background(Color(.secondarySystemGroupedBackground))
////                        .clipShape(RoundedRectangle(cornerRadius: 10))
////                }
////                .buttonStyle(.plain)
////                .disabled((currentIndex ?? activeList.count - 1) >= activeList.count - 1)
////            }
////        }
////        .padding(.horizontal, 14)
////        .padding(.top, 8)
////        .padding(.bottom, 74)
////        .background(Color(.systemGroupedBackground))
////        .navigationTitle(positionTitle)
////        .navigationBarTitleDisplayMode(.inline)
////    }
////
////    private var positionTitle: String {
////        if let idx = currentIndex, !activeList.isEmpty {
////            return "\(idx + 1) of \(activeList.count)"
////        }
////        return liveHeuristic.id
////    }
////
////    private func goPrevious() {
////        guard let idx = currentIndex, idx > 0 else { return }
////        withAnimation(.snappy(duration: 0.18)) {
////            currentID = activeList[idx - 1].id
////        }
////    }
////
////    private func goNext() {
////        guard let idx = currentIndex, idx + 1 < activeList.count else { return }
////        withAnimation(.snappy(duration: 0.18)) {
////            currentID = activeList[idx + 1].id
////        }
////    }
////
////    private func compactTag(icon: String, text: String) -> some View {
////        HStack(spacing: 6) {
////            Image(systemName: icon)
////                .font(.caption.weight(.semibold))
////                .foregroundStyle(.secondary)
////            Text(text)
////                .font(.caption.weight(.semibold))
////                .lineLimit(1)
////        }
////        .padding(.horizontal, 10)
////        .padding(.vertical, 7)
////        .frame(maxWidth: .infinity, alignment: .leading)
////        .background(Color(.secondarySystemGroupedBackground))
////        .clipShape(RoundedRectangle(cornerRadius: 8))
////    }
////
////    private func severityBadgeColor(_ severity: SeverityLevel) -> Color {
////        switch severity {
////        case .critical: return .red
////        case .high: return .orange
////        case .medium: return .yellow
////        case .low: return .green
////        }
////    }
////}
////
////
////
////
////
//////import SwiftUI
//////
//////struct TestHeuristicRowView: View {
//////    let item: TestHeuristic
//////    var showPlatformBadge: Bool = true
//////    var viewModel: BreakItViewModel? = nil
//////
//////    var body: some View {
//////        HStack(alignment: .center, spacing: 12) {
//////            // Left severity accent bar for instant visual triage
//////            RoundedRectangle(cornerRadius: 3)
//////                .fill(severityColor(item.severity))
//////                .frame(width: 4, height: 48)
//////
//////            VStack(alignment: .leading, spacing: 5) {
//////                HStack(spacing: 6) {
//////                    Text(item.id)
//////                        .font(.caption.monospaced().weight(.bold))
//////                        .foregroundStyle(.secondary)
//////
//////                    if showPlatformBadge {
//////                        Text(item.platform)
//////                            .font(.caption2.weight(.semibold))
//////                            .padding(.horizontal, 7)
//////                            .padding(.vertical, 2)
//////                            .background(Color.accentColor.opacity(0.16))
//////                            .foregroundStyle(Color.accentColor)
//////                            .clipShape(Capsule())
//////                    }
//////
//////                    Text(item.severity.rawValue)
//////                        .font(.caption2.weight(.bold))
//////                        .foregroundStyle(severityColor(item.severity))
//////                }
//////
//////                Text(item.title)
//////                    .font(.subheadline.weight(.semibold))
//////                    .foregroundStyle(.primary)
//////                    .lineLimit(2)
//////                    .multilineTextAlignment(.leading)
//////            }
//////
//////            Spacer(minLength: 6)
//////
//////            // Quick inline triage buttons if viewModel is passed
//////            if let vm = viewModel {
//////                HStack(spacing: 8) {
//////                    Button {
//////                        vm.toggleSaved(for: item)
//////                    } label: {
//////                        Image(systemName: item.isSaved ? "bookmark.fill" : "bookmark")
//////                            .font(.subheadline)
//////                            .foregroundStyle(item.isSaved ? Color.accentColor : .secondary)
//////                            .frame(width: 30, height: 30)
//////                            .background(Color(.tertiarySystemFill))
//////                            .clipShape(Circle())
//////                    }
//////                    .buttonStyle(.plain)
//////
//////                    Button {
//////                        vm.toggleCompletion(for: item)
//////                    } label: {
//////                        Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
//////                            .font(.subheadline)
//////                            .foregroundStyle(item.isCompleted ? .green : .secondary)
//////                            .frame(width: 30, height: 30)
//////                            .background(Color(.tertiarySystemFill))
//////                            .clipShape(Circle())
//////                    }
//////                    .buttonStyle(.plain)
//////                }
//////            } else {
//////                if item.isSaved {
//////                    Image(systemName: "bookmark.fill")
//////                        .font(.caption)
//////                        .foregroundStyle(Color.accentColor)
//////                }
//////
//////                if item.isCompleted {
//////                    Image(systemName: "checkmark.circle.fill")
//////                        .foregroundStyle(.green)
//////                }
//////            }
//////
//////            Image(systemName: "chevron.right")
//////                .font(.caption.weight(.semibold))
//////                .foregroundStyle(.tertiary)
//////        }
//////        .padding(.horizontal, 12)
//////        .padding(.vertical, 11)
//////        .background(Color(.secondarySystemGroupedBackground))
//////        .clipShape(RoundedRectangle(cornerRadius: 12))
//////    }
//////
//////    private func severityColor(_ severity: SeverityLevel) -> Color {
//////        switch severity {
//////        case .critical: return .red
//////        case .high: return .orange
//////        case .medium: return .yellow
//////        case .low: return .green
//////        }
//////    }
//////}
//////
//////struct TestHeuristicDetailView: View {
//////    let heuristic: TestHeuristic
//////    @ObservedObject var viewModel: BreakItViewModel
//////    var siblings: [TestHeuristic] = []
//////
//////    @State private var currentID: String
//////
//////    init(heuristic: TestHeuristic, viewModel: BreakItViewModel, siblings: [TestHeuristic] = []) {
//////        self.heuristic = heuristic
//////        self.viewModel = viewModel
//////        self.siblings = siblings
//////        _currentID = State(initialValue: heuristic.id)
//////    }
//////
//////    private var activeList: [TestHeuristic] {
//////        siblings.isEmpty ? viewModel.allTestCases : siblings
//////    }
//////
//////    private var currentIndex: Int? {
//////        activeList.firstIndex(where: { $0.id == currentID })
//////    }
//////
//////    private var liveHeuristic: TestHeuristic {
//////        viewModel.allTestCases.first(where: { $0.id == currentID }) ?? heuristic
//////    }
//////
//////    var body: some View {
//////        VStack(spacing: 10) {
//////            // 1. Header Card (ID, Severity, Blocker status & Title)
//////            VStack(alignment: .leading, spacing: 6) {
//////                HStack(spacing: 8) {
//////                    Text(liveHeuristic.id)
//////                        .font(.footnote.monospaced().bold())
//////                        .foregroundStyle(Color.accentColor)
//////
//////                    Text(liveHeuristic.severity.rawValue.uppercased())
//////                        .font(.caption.weight(.bold))
//////                        .padding(.horizontal, 8)
//////                        .padding(.vertical, 2)
//////                        .background(severityBadgeColor(liveHeuristic.severity).opacity(0.2))
//////                        .foregroundStyle(severityBadgeColor(liveHeuristic.severity))
//////                        .clipShape(Capsule())
//////
//////                    Spacer()
//////
//////                    if liveHeuristic.isReleaseBlocker {
//////                        Label("Blocker", systemImage: "exclamationmark.triangle.fill")
//////                            .font(.caption.weight(.bold))
//////                            .foregroundStyle(.red)
//////                    } else if liveHeuristic.isCompleted {
//////                        Label("Passed", systemImage: "checkmark.seal.fill")
//////                            .font(.caption.weight(.bold))
//////                            .foregroundStyle(.green)
//////                    }
//////                }
//////
//////                Text(liveHeuristic.title)
//////                    .font(.headline)
//////                    .foregroundStyle(.primary)
//////                    .lineLimit(3)
//////                    .minimumScaleFactor(0.9)
//////            }
//////            .padding(12)
//////            .frame(maxWidth: .infinity, alignment: .leading)
//////            .background(Color(.secondarySystemGroupedBackground))
//////            .clipShape(RoundedRectangle(cornerRadius: 12))
//////
//////            // 2. Single-Line Metadata Strip (Scannable at a glance)
//////            HStack(spacing: 8) {
//////                compactTag(icon: "iphone", text: "\(liveHeuristic.platform) • \(liveHeuristic.domain)")
//////                compactTag(icon: "shield.lefthalf.filled", text: "Risk \(liveHeuristic.calculateRiskScore())/8")
//////            }
//////
//////            // 3. Numbered Steps: How to Break It
//////            VStack(alignment: .leading, spacing: 8) {
//////                HStack {
//////                    Label("How to Break It", systemImage: "bolt.shield.fill")
//////                        .font(.subheadline.weight(.bold))
//////                        .foregroundStyle(.orange)
//////                    Spacer()
//////                    Text(liveHeuristic.tier)
//////                        .font(.caption.weight(.medium))
//////                        .foregroundStyle(.secondary)
//////                }
//////
//////                VStack(alignment: .leading, spacing: 7) {
//////                    ForEach(Array(liveHeuristic.breakSteps.enumerated()), id: \.offset) { index, step in
//////                        HStack(alignment: .top, spacing: 9) {
//////                            Text("\(index + 1)")
//////                                .font(.caption.monospacedDigit().bold())
//////                                .foregroundStyle(.white)
//////                                .frame(width: 20, height: 20)
//////                                .background(Color.orange.opacity(0.85))
//////                                .clipShape(Circle())
//////
//////                            Text(step)
//////                                .font(.subheadline)
//////                                .foregroundStyle(.primary)
//////                                .fixedSize(horizontal: false, vertical: true)
//////                                .lineLimit(4)
//////                                .minimumScaleFactor(0.88)
//////                        }
//////                    }
//////                }
//////            }
//////            .padding(12)
//////            .frame(maxWidth: .infinity, alignment: .leading)
//////            .background(Color(.secondarySystemGroupedBackground))
//////            .clipShape(RoundedRectangle(cornerRadius: 12))
//////
//////            // 4. Expected Behavior Card
//////            VStack(alignment: .leading, spacing: 6) {
//////                Label("Expected Behavior", systemImage: "checkmark.shield.fill")
//////                    .font(.subheadline.weight(.bold))
//////                    .foregroundStyle(.green)
//////
//////                Text(liveHeuristic.expectedBehavior)
//////                    .font(.subheadline)
//////                    .foregroundStyle(.primary)
//////                    .fixedSize(horizontal: false, vertical: true)
//////                    .lineLimit(4)
//////                    .minimumScaleFactor(0.88)
//////            }
//////            .padding(12)
//////            .frame(maxWidth: .infinity, alignment: .leading)
//////            .background(Color(.secondarySystemGroupedBackground))
//////            .clipShape(RoundedRectangle(cornerRadius: 12))
//////
//////            Spacer(minLength: 0)
//////
//////            // 5. Action & Fast Previous/Next Stepper Row
//////            HStack(spacing: 8) {
//////                Button {
//////                    goPrevious()
//////                } label: {
//////                    Image(systemName: "chevron.left")
//////                        .font(.subheadline.weight(.bold))
//////                        .frame(width: 42, height: 42)
//////                        .background(Color(.secondarySystemGroupedBackground))
//////                        .clipShape(RoundedRectangle(cornerRadius: 10))
//////                }
//////                .buttonStyle(.plain)
//////                .disabled((currentIndex ?? 0) <= 0)
//////
//////                Button {
//////                    viewModel.toggleSaved(for: liveHeuristic)
//////                } label: {
//////                    Label(
//////                        liveHeuristic.isSaved ? "Saved" : "Save",
//////                        systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
//////                    )
//////                    .font(.subheadline.weight(.semibold))
//////                    .frame(maxWidth: .infinity, minHeight: 42)
//////                    .background(Color(.secondarySystemGroupedBackground))
//////                    .clipShape(RoundedRectangle(cornerRadius: 10))
//////                }
//////                .buttonStyle(.plain)
//////
//////                Button {
//////                    viewModel.toggleCompletion(for: liveHeuristic)
//////                } label: {
//////                    Label(
//////                        liveHeuristic.isCompleted ? "Passed" : "Pass",
//////                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
//////                    )
//////                    .font(.subheadline.weight(.semibold))
//////                    .frame(maxWidth: .infinity, minHeight: 42)
//////                    .background(liveHeuristic.isCompleted ? Color.green.opacity(0.22) : Color.accentColor.opacity(0.2))
//////                    .foregroundStyle(liveHeuristic.isCompleted ? .green : Color.accentColor)
//////                    .clipShape(RoundedRectangle(cornerRadius: 10))
//////                }
//////                .buttonStyle(.plain)
//////
//////                Button {
//////                    goNext()
//////                } label: {
//////                    Image(systemName: "chevron.right")
//////                        .font(.subheadline.weight(.bold))
//////                        .frame(width: 42, height: 42)
//////                        .background(Color(.secondarySystemGroupedBackground))
//////                        .clipShape(RoundedRectangle(cornerRadius: 10))
//////                }
//////                .buttonStyle(.plain)
//////                .disabled((currentIndex ?? activeList.count - 1) >= activeList.count - 1)
//////            }
//////        }
//////        .padding(.horizontal, 14)
//////        .padding(.top, 8)
//////        .padding(.bottom, 74)
//////        .background(Color(.systemGroupedBackground))
//////        .navigationTitle(positionTitle)
//////        .navigationBarTitleDisplayMode(.inline)
//////    }
//////
//////    private var positionTitle: String {
//////        if let idx = currentIndex, !activeList.isEmpty {
//////            return "\(idx + 1) of \(activeList.count)"
//////        }
//////        return liveHeuristic.id
//////    }
//////
//////    private func goPrevious() {
//////        guard let idx = currentIndex, idx > 0 else { return }
//////        withAnimation(.snappy(duration: 0.18)) {
//////            currentID = activeList[idx - 1].id
//////        }
//////    }
//////
//////    private func goNext() {
//////        guard let idx = currentIndex, idx + 1 < activeList.count else { return }
//////        withAnimation(.snappy(duration: 0.18)) {
//////            currentID = activeList[idx + 1].id
//////        }
//////    }
//////
//////    private func compactTag(icon: String, text: String) -> some View {
//////        HStack(spacing: 6) {
//////            Image(systemName: icon)
//////                .font(.caption.weight(.semibold))
//////                .foregroundStyle(.secondary)
//////            Text(text)
//////                .font(.caption.weight(.semibold))
//////                .lineLimit(1)
//////        }
//////        .padding(.horizontal, 10)
//////        .padding(.vertical, 7)
//////        .frame(maxWidth: .infinity, alignment: .leading)
//////        .background(Color(.secondarySystemGroupedBackground))
//////        .clipShape(RoundedRectangle(cornerRadius: 8))
//////    }
//////
//////    private func severityBadgeColor(_ severity: SeverityLevel) -> Color {
//////        switch severity {
//////        case .critical: return .red
//////        case .high: return .orange
//////        case .medium: return .yellow
//////        case .low: return .green
//////        }
//////    }
//////}
//////
//////
//////
//////
//////
////////import SwiftUI
////////
////////struct TestHeuristicRowView: View {
////////    let item: TestHeuristic
////////    var showPlatformBadge: Bool = true
////////
////////    var body: some View {
////////        HStack(alignment: .center, spacing: 12) {
////////            VStack(alignment: .leading, spacing: 6) {
////////                HStack(spacing: 8) {
////////                    Text(item.id)
////////                        .font(.caption.monospaced().weight(.semibold))
////////                        .foregroundStyle(.secondary)
////////
////////                    if showPlatformBadge {
////////                        Text(item.platform)
////////                            .font(.caption2.weight(.semibold))
////////                            .padding(.horizontal, 7)
////////                            .padding(.vertical, 2)
////////                            .background(Color.accentColor.opacity(0.14))
////////                            .foregroundStyle(Color.accentColor)
////////                            .clipShape(Capsule())
////////                    }
////////
////////                    Text(item.severity.rawValue)
////////                        .font(.caption2.weight(.semibold))
////////                        .foregroundStyle(severityColor(item.severity))
////////                }
////////
////////                Text(item.title)
////////                    .font(.subheadline.weight(.medium))
////////                    .foregroundStyle(.primary)
////////                    .lineLimit(2)
////////                    .multilineTextAlignment(.leading)
////////            }
////////
////////            Spacer(minLength: 8)
////////
////////            if item.isSaved {
////////                Image(systemName: "bookmark.fill")
////////                    .font(.caption)
////////                    .foregroundStyle(Color.accentColor)
////////            }
////////
////////            if item.isCompleted {
////////                Image(systemName: "checkmark.circle.fill")
////////                    .foregroundStyle(.green)
////////            }
////////
////////            Image(systemName: "chevron.right")
////////                .font(.caption.weight(.semibold))
////////                .foregroundStyle(.tertiary)
////////        }
////////        .padding(14)
////////        .background(Color(.secondarySystemGroupedBackground))
////////        .clipShape(RoundedRectangle(cornerRadius: 12))
////////    }
////////
////////    private func severityColor(_ severity: SeverityLevel) -> Color {
////////        switch severity {
////////        case .critical: return .red
////////        case .high: return .orange
////////        case .medium: return .yellow
////////        case .low: return .green
////////        }
////////    }
////////}
////////
////////struct TestHeuristicDetailView: View {
////////    let heuristic: TestHeuristic
////////    @ObservedObject var viewModel: BreakItViewModel
////////
////////    private var liveHeuristic: TestHeuristic {
////////        viewModel.allTestCases.first(where: { $0.id == heuristic.id }) ?? heuristic
////////    }
////////
////////    var body: some View {
////////        ScrollView {
////////            VStack(alignment: .leading, spacing: 12) {
////////                // Header: ID, Severity, Release Blocker flag & Title
////////                VStack(alignment: .leading, spacing: 6) {
////////                    HStack(spacing: 8) {
////////                        Text(liveHeuristic.id)
////////                            .font(.caption.monospaced().bold())
////////                            .foregroundStyle(Color.accentColor)
////////
////////                        Text(liveHeuristic.severity.rawValue.uppercased())
////////                            .font(.caption2.weight(.bold))
////////                            .padding(.horizontal, 8)
////////                            .padding(.vertical, 3)
////////                            .background(severityBadgeColor(liveHeuristic.severity).opacity(0.18))
////////                            .foregroundStyle(severityBadgeColor(liveHeuristic.severity))
////////                            .clipShape(Capsule())
////////
////////                        Spacer()
////////
////////                        if liveHeuristic.isReleaseBlocker {
////////                            Label("Blocker", systemImage: "exclamationmark.triangle.fill")
////////                                .font(.caption2.weight(.bold))
////////                                .foregroundStyle(.red)
////////                        }
////////                    }
////////
////////                    Text(liveHeuristic.title)
////////                        .font(.headline)
////////                        .fixedSize(horizontal: false, vertical: true)
////////                }
////////                .padding(12)
////////                .frame(maxWidth: .infinity, alignment: .leading)
////////                .background(Color(.secondarySystemGroupedBackground))
////////                .clipShape(RoundedRectangle(cornerRadius: 12))
////////
////////                // Compact Metadata Grid (ISTQB / OWASP classification + Risk metrics)
////////                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
////////                    metaPill(label: "Platform / Domain", value: "\(liveHeuristic.platform) • \(liveHeuristic.domain)")
////////                    metaPill(label: "Tier / Technique", value: "\(liveHeuristic.tier) • \(liveHeuristic.technique)")
////////                    metaPill(label: "Risk Score", value: "\(liveHeuristic.calculateRiskScore()) / 8")
////////                    metaPill(label: "Scale Weight", value: "+\(liveHeuristic.scaleReadinessImpact()) pts")
////////                }
////////
////////                // Side-by-side / tight Test Execution blocks: Break Vector & Expected Gate
////////                VStack(alignment: .leading, spacing: 4) {
////////                    Label("How to Break It", systemImage: "bolt.shield.fill")
////////                        .font(.caption.weight(.bold))
////////                        .foregroundStyle(.orange)
////////                    Text(liveHeuristic.howToBreakIt)
////////                        .font(.caption)
////////                        .foregroundStyle(.primary)
////////                        .fixedSize(horizontal: false, vertical: true)
////////                }
////////                .padding(12)
////////                .frame(maxWidth: .infinity, alignment: .leading)
////////                .background(Color(.secondarySystemGroupedBackground))
////////                .clipShape(RoundedRectangle(cornerRadius: 12))
////////
////////                VStack(alignment: .leading, spacing: 4) {
////////                    Label("Expected Behavior", systemImage: "checkmark.shield.fill")
////////                        .font(.caption.weight(.bold))
////////                        .foregroundStyle(.green)
////////                    Text(liveHeuristic.expectedBehavior)
////////                        .font(.caption)
////////                        .foregroundStyle(.primary)
////////                        .fixedSize(horizontal: false, vertical: true)
////////                }
////////                .padding(12)
////////                .frame(maxWidth: .infinity, alignment: .leading)
////////                .background(Color(.secondarySystemGroupedBackground))
////////                .clipShape(RoundedRectangle(cornerRadius: 12))
////////
////////                // Compact Action Row
////////                HStack(spacing: 10) {
////////                    Button {
////////                        viewModel.toggleSaved(for: liveHeuristic)
////////                    } label: {
////////                        Label(
////////                            liveHeuristic.isSaved ? "Saved" : "Release Run",
////////                            systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
////////                        )
////////                        .font(.caption.weight(.semibold))
////////                        .frame(maxWidth: .infinity)
////////                        .padding(.vertical, 10)
////////                        .background(Color(.secondarySystemGroupedBackground))
////////                        .clipShape(RoundedRectangle(cornerRadius: 10))
////////                    }
////////                    .buttonStyle(.plain)
////////
////////                    Button {
////////                        viewModel.toggleCompletion(for: liveHeuristic)
////////                    } label: {
////////                        Label(
////////                            liveHeuristic.isCompleted ? "Passed" : "Mark Passed",
////////                            systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
////////                        )
////////                        .font(.caption.weight(.semibold))
////////                        .frame(maxWidth: .infinity)
////////                        .padding(.vertical, 10)
////////                        .background(liveHeuristic.isCompleted ? Color.green.opacity(0.2) : Color.accentColor.opacity(0.18))
////////                        .foregroundStyle(liveHeuristic.isCompleted ? .green : Color.accentColor)
////////                        .clipShape(RoundedRectangle(cornerRadius: 10))
////////                    }
////////                    .buttonStyle(.plain)
////////                }
////////            }
////////            .padding(14)
////////            .padding(.bottom, 76)
////////        }
////////        .background(Color(.systemGroupedBackground))
////////        .navigationTitle(liveHeuristic.id)
////////        .navigationBarTitleDisplayMode(.inline)
////////    }
////////
////////    private func metaPill(label: String, value: String) -> some View {
////////        VStack(alignment: .leading, spacing: 2) {
////////            Text(label)
////////                .font(.caption2)
////////                .foregroundStyle(.secondary)
////////            Text(value)
////////                .font(.caption.weight(.semibold))
////////                .lineLimit(2)
////////        }
////////        .padding(10)
////////        .frame(maxWidth: .infinity, alignment: .leading)
////////        .background(Color(.secondarySystemGroupedBackground))
////////        .clipShape(RoundedRectangle(cornerRadius: 10))
////////    }
////////
////////    private func severityBadgeColor(_ severity: SeverityLevel) -> Color {
////////        switch severity {
////////        case .critical: return .red
////////        case .high: return .orange
////////        case .medium: return .yellow
////////        case .low: return .green
////////        }
////////    }
////////}
////////
////////
////////
////////
//////////import SwiftUI
//////////
//////////struct TestHeuristicRowView: View {
//////////    let item: TestHeuristic
//////////    var showPlatformBadge: Bool = true
//////////
//////////    var body: some View {
//////////        HStack(alignment: .center, spacing: 12) {
//////////            VStack(alignment: .leading, spacing: 6) {
//////////                HStack(spacing: 8) {
//////////                    Text(item.id)
//////////                        .font(.caption.monospaced().weight(.semibold))
//////////                        .foregroundStyle(.secondary)
//////////
//////////                    if showPlatformBadge {
//////////                        Text(item.platform)
//////////                            .font(.caption2.weight(.semibold))
//////////                            .padding(.horizontal, 7)
//////////                            .padding(.vertical, 2)
//////////                            .background(Color.accentColor.opacity(0.14))
//////////                            .foregroundStyle(Color.accentColor)
//////////                            .clipShape(Capsule())
//////////                    }
//////////
//////////                    Text(item.severity.rawValue)
//////////                        .font(.caption2.weight(.semibold))
//////////                        .foregroundStyle(severityColor(item.severity))
//////////                }
//////////
//////////                Text(item.title)
//////////                    .font(.subheadline.weight(.medium))
//////////                    .foregroundStyle(.primary)
//////////                    .lineLimit(2)
//////////                    .multilineTextAlignment(.leading)
//////////            }
//////////
//////////            Spacer(minLength: 8)
//////////
//////////            if item.isSaved {
//////////                Image(systemName: "bookmark.fill")
//////////                    .font(.caption)
//////////                    .foregroundStyle(Color.accentColor)
//////////            }
//////////
//////////            if item.isCompleted {
//////////                Image(systemName: "checkmark.circle.fill")
//////////                    .foregroundStyle(.green)
//////////            }
//////////
//////////            Image(systemName: "chevron.right")
//////////                .font(.caption.weight(.semibold))
//////////                .foregroundStyle(.tertiary)
//////////        }
//////////        .padding(14)
//////////        .background(Color(.secondarySystemGroupedBackground))
//////////        .clipShape(RoundedRectangle(cornerRadius: 12))
//////////    }
//////////
//////////    private func severityColor(_ severity: SeverityLevel) -> Color {
//////////        switch severity {
//////////        case .critical: return .red
//////////        case .high: return .orange
//////////        case .medium: return .yellow
//////////        case .low: return .green
//////////        }
//////////    }
//////////}
//////////
//////////struct TestHeuristicDetailView: View {
//////////    let heuristic: TestHeuristic
//////////    @ObservedObject var viewModel: BreakItViewModel
//////////
//////////    private var liveHeuristic: TestHeuristic {
//////////        viewModel.allTestCases.first(where: { $0.id == heuristic.id }) ?? heuristic
//////////    }
//////////
//////////    var body: some View {
//////////        List {
//////////            Section {
//////////                VStack(alignment: .leading, spacing: 8) {
//////////                    HStack {
//////////                        Text(liveHeuristic.id)
//////////                            .font(.caption.monospaced().bold())
//////////                            .foregroundStyle(Color.accentColor)
//////////                        Text("•")
//////////                            .foregroundStyle(.secondary)
//////////                        Text(liveHeuristic.platform)
//////////                            .font(.caption.weight(.medium))
//////////                            .foregroundStyle(.secondary)
//////////                        Text("•")
//////////                            .foregroundStyle(.secondary)
//////////                        Text(liveHeuristic.domain)
//////////                            .font(.caption.weight(.medium))
//////////                            .foregroundStyle(.secondary)
//////////                    }
//////////
//////////                    Text(liveHeuristic.title)
//////////                        .font(.headline)
//////////                }
//////////                .padding(.vertical, 4)
//////////            }
//////////
//////////            Section("Tier & Technique") {
//////////                LabeledContent("Tier", value: liveHeuristic.tier)
//////////                LabeledContent("Technique", value: liveHeuristic.technique)
//////////                LabeledContent("Severity", value: liveHeuristic.severity.rawValue)
//////////            }
//////////
//////////            Section("How to Break It") {
//////////                Text(liveHeuristic.howToBreakIt)
//////////                    .font(.subheadline)
//////////            }
//////////
//////////            Section("Expected Behavior") {
//////////                Text(liveHeuristic.expectedBehavior)
//////////                    .font(.subheadline)
//////////            }
//////////
//////////            Section("Release Gate") {
//////////                LabeledContent("Risk Score", value: "\(liveHeuristic.calculateRiskScore()) / 8")
//////////                LabeledContent("Readiness Weight", value: "+\(liveHeuristic.scaleReadinessImpact()) pts")
//////////
//////////                if liveHeuristic.isReleaseBlocker {
//////////                    Label("Release Blocker", systemImage: "exclamationmark.triangle.fill")
//////////                        .font(.caption.weight(.semibold))
//////////                        .foregroundStyle(.red)
//////////                }
//////////
//////////                Button {
//////////                    viewModel.toggleSaved(for: liveHeuristic)
//////////                } label: {
//////////                    Label(
//////////                        liveHeuristic.isSaved ? "In Release Run (Saved)" : "Add to Release Run",
//////////                        systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
//////////                    )
//////////                }
//////////
//////////                Button {
//////////                    viewModel.toggleCompletion(for: liveHeuristic)
//////////                } label: {
//////////                    Label(
//////////                        liveHeuristic.isCompleted ? "Verified / Passed" : "Mark Passed",
//////////                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
//////////                    )
//////////                    .foregroundStyle(liveHeuristic.isCompleted ? .green : .accentColor)
//////////                }
//////////            }
//////////        }
//////////        .navigationTitle(liveHeuristic.id)
//////////        .navigationBarTitleDisplayMode(.inline)
//////////    }
//////////}
//////////
//////////
//////////
//////////
////////////import SwiftUI
////////////
////////////struct TestHeuristicRowView: View {
////////////    let item: TestHeuristic
////////////    var showPlatformBadge: Bool = true
////////////
////////////    var body: some View {
////////////        HStack(alignment: .center, spacing: 12) {
////////////            VStack(alignment: .leading, spacing: 6) {
////////////                HStack(spacing: 8) {
////////////                    Text(item.id)
////////////                        .font(.caption.monospaced().weight(.semibold))
////////////                        .foregroundStyle(.secondary)
////////////
////////////                    if showPlatformBadge {
////////////                        Text(item.platform)
////////////                            .font(.caption2.weight(.semibold))
////////////                            .padding(.horizontal, 7)
////////////                            .padding(.vertical, 2)
////////////                            .background(Color.accentColor.opacity(0.14))
////////////                            .foregroundStyle(Color.accentColor)
////////////                            .clipShape(Capsule())
////////////                    }
////////////
////////////                    Text(item.severity.rawValue)
////////////                        .font(.caption2.weight(.semibold))
////////////                        .foregroundStyle(severityColor(item.severity))
////////////                }
////////////
////////////                Text(item.title)
////////////                    .font(.subheadline.weight(.medium))
////////////                    .foregroundStyle(.primary)
////////////                    .lineLimit(2)
////////////                    .multilineTextAlignment(.leading)
////////////            }
////////////
////////////            Spacer(minLength: 8)
////////////
////////////            if item.isSaved {
////////////                Image(systemName: "bookmark.fill")
////////////                    .font(.caption)
////////////                    .foregroundStyle(Color.accentColor)
////////////            }
////////////
////////////            if item.isCompleted {
////////////                Image(systemName: "checkmark.circle.fill")
////////////                    .foregroundStyle(.green)
////////////            }
////////////
////////////            Image(systemName: "chevron.right")
////////////                .font(.caption.weight(.semibold))
////////////                .foregroundStyle(.tertiary)
////////////        }
////////////        .padding(14)
////////////        .background(Color(.secondarySystemGroupedBackground))
////////////        .clipShape(RoundedRectangle(cornerRadius: 12))
////////////    }
////////////
////////////    private func severityColor(_ severity: SeverityLevel) -> Color {
////////////        switch severity {
////////////        case .critical: return .red
////////////        case .high: return .orange
////////////        case .medium: return .yellow
////////////        case .low: return .green
////////////        }
////////////    }
////////////}
////////////
////////////struct TestHeuristicDetailView: View {
////////////    let heuristic: TestHeuristic
////////////    @ObservedObject var viewModel: BreakItViewModel
////////////
////////////    private var liveHeuristic: TestHeuristic {
////////////        viewModel.allTestCases.first(where: { $0.id == heuristic.id }) ?? heuristic
////////////    }
////////////
////////////    var body: some View {
////////////        List {
////////////            Section {
////////////                VStack(alignment: .leading, spacing: 8) {
////////////                    HStack {
////////////                        Text(liveHeuristic.id)
////////////                            .font(.caption.monospaced().bold())
////////////                            .foregroundStyle(Color.accentColor)
////////////                        Text("•")
////////////                            .foregroundStyle(.secondary)
////////////                        Text(liveHeuristic.platform)
////////////                            .font(.caption.weight(.medium))
////////////                            .foregroundStyle(.secondary)
////////////                        Text("•")
////////////                            .foregroundStyle(.secondary)
////////////                        Text(liveHeuristic.domain)
////////////                            .font(.caption.weight(.medium))
////////////                            .foregroundStyle(.secondary)
////////////                    }
////////////
////////////                    Text(liveHeuristic.title)
////////////                        .font(.headline)
////////////                }
////////////                .padding(.vertical, 4)
////////////            }
////////////
////////////            Section("Tier & Technique") {
////////////                LabeledContent("Tier", value: liveHeuristic.tier)
////////////                LabeledContent("Technique", value: liveHeuristic.technique)
////////////                LabeledContent("Severity", value: liveHeuristic.severity.rawValue)
////////////            }
////////////
////////////            Section("How to Break It") {
////////////                Text(liveHeuristic.howToBreakIt)
////////////                    .font(.subheadline)
////////////            }
////////////
////////////            Section("Expected Behavior") {
////////////                Text(liveHeuristic.expectedBehavior)
////////////                    .font(.subheadline)
////////////            }
////////////
////////////            Section("Million-User Release Gate") {
////////////                LabeledContent("Risk Score", value: "\(liveHeuristic.calculateRiskScore()) / 8")
////////////                LabeledContent("Readiness Weight", value: "+\(liveHeuristic.scaleReadinessImpact()) pts")
////////////
////////////                if liveHeuristic.isReleaseBlocker {
////////////                    Label("Release Blocker for Scale", systemImage: "exclamationmark.triangle.fill")
////////////                        .font(.caption.weight(.semibold))
////////////                        .foregroundStyle(.red)
////////////                }
////////////
////////////                Button {
////////////                    viewModel.toggleSaved(for: liveHeuristic)
////////////                } label: {
////////////                    Label(
////////////                        liveHeuristic.isSaved ? "In Release Run (Saved)" : "Add to Release Run",
////////////                        systemImage: liveHeuristic.isSaved ? "bookmark.fill" : "bookmark"
////////////                    )
////////////                }
////////////
////////////                Button {
////////////                    viewModel.toggleCompletion(for: liveHeuristic)
////////////                } label: {
////////////                    Label(
////////////                        liveHeuristic.isCompleted ? "Verified / Passed" : "Mark Passed",
////////////                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
////////////                    )
////////////                    .foregroundStyle(liveHeuristic.isCompleted ? .green : .accentColor)
////////////                }
////////////            }
////////////        }
////////////        .navigationTitle(liveHeuristic.id)
////////////        .navigationBarTitleDisplayMode(.inline)
////////////    }
////////////}
////////////
////////////
//////////////import SwiftUI
//////////////
//////////////struct TestHeuristicRowView: View {
//////////////    let item: TestHeuristic
//////////////    var showPlatformBadge: Bool = true
//////////////
//////////////    var body: some View {
//////////////        HStack(alignment: .center, spacing: 12) {
//////////////            VStack(alignment: .leading, spacing: 6) {
//////////////                HStack(spacing: 8) {
//////////////                    Text(item.id)
//////////////                        .font(.caption.monospaced().weight(.semibold))
//////////////                        .foregroundStyle(.secondary)
//////////////
//////////////                    if showPlatformBadge {
//////////////                        Text(item.platform)
//////////////                            .font(.caption2.weight(.semibold))
//////////////                            .padding(.horizontal, 7)
//////////////                            .padding(.vertical, 2)
//////////////                            .background(Color.accentColor.opacity(0.14))
//////////////                            .foregroundStyle(Color.accentColor)
//////////////                            .clipShape(Capsule())
//////////////                    }
//////////////
//////////////                    Text(item.severity.rawValue)
//////////////                        .font(.caption2.weight(.semibold))
//////////////                        .foregroundStyle(severityColor(item.severity))
//////////////                }
//////////////
//////////////                Text(item.title)
//////////////                    .font(.subheadline.weight(.medium))
//////////////                    .foregroundStyle(.primary)
//////////////                    .lineLimit(2)
//////////////                    .multilineTextAlignment(.leading)
//////////////            }
//////////////
//////////////            Spacer(minLength: 8)
//////////////
//////////////            if item.isCompleted {
//////////////                Image(systemName: "checkmark.circle.fill")
//////////////                    .foregroundStyle(.green)
//////////////            }
//////////////
//////////////            Image(systemName: "chevron.right")
//////////////                .font(.caption.weight(.semibold))
//////////////                .foregroundStyle(.tertiary)
//////////////        }
//////////////        .padding(14)
//////////////        .background(Color(.secondarySystemGroupedBackground))
//////////////        .clipShape(RoundedRectangle(cornerRadius: 12))
//////////////    }
//////////////
//////////////    private func severityColor(_ severity: SeverityLevel) -> Color {
//////////////        switch severity {
//////////////        case .critical: return .red
//////////////        case .high: return .orange
//////////////        case .medium: return .yellow
//////////////        case .low: return .green
//////////////        }
//////////////    }
//////////////}
//////////////
//////////////struct TestHeuristicDetailView: View {
//////////////    let heuristic: TestHeuristic
//////////////    @ObservedObject var viewModel: BreakItViewModel
//////////////
//////////////    private var liveHeuristic: TestHeuristic {
//////////////        viewModel.allTestCases.first(where: { $0.id == heuristic.id }) ?? heuristic
//////////////    }
//////////////
//////////////    var body: some View {
//////////////        List {
//////////////            Section {
//////////////                VStack(alignment: .leading, spacing: 8) {
//////////////                    HStack {
//////////////                        Text(liveHeuristic.id)
//////////////                            .font(.caption.monospaced().bold())
//////////////                            .foregroundStyle(Color.accentColor)
//////////////                        Text("•")
//////////////                            .foregroundStyle(.secondary)
//////////////                        Text(liveHeuristic.platform)
//////////////                            .font(.caption.weight(.medium))
//////////////                            .foregroundStyle(.secondary)
//////////////                        Text("•")
//////////////                            .foregroundStyle(.secondary)
//////////////                        Text(liveHeuristic.domain)
//////////////                            .font(.caption.weight(.medium))
//////////////                            .foregroundStyle(.secondary)
//////////////                    }
//////////////
//////////////                    Text(liveHeuristic.title)
//////////////                        .font(.headline)
//////////////                }
//////////////                .padding(.vertical, 4)
//////////////            }
//////////////
//////////////            Section("Tier & Technique") {
//////////////                LabeledContent("Tier", value: liveHeuristic.tier)
//////////////                LabeledContent("Technique", value: liveHeuristic.technique)
//////////////                LabeledContent("Severity", value: liveHeuristic.severity.rawValue)
//////////////            }
//////////////
//////////////            Section("How to Break It") {
//////////////                Text(liveHeuristic.howToBreakIt)
//////////////                    .font(.subheadline)
//////////////            }
//////////////
//////////////            Section("Expected Behavior") {
//////////////                Text(liveHeuristic.expectedBehavior)
//////////////                    .font(.subheadline)
//////////////            }
//////////////
//////////////            Section("Audit & Risk") {
//////////////                LabeledContent("Risk Score", value: "\(liveHeuristic.calculateRiskScore()) / 8")
//////////////
//////////////                if liveHeuristic.isReleaseBlocker {
//////////////                    Label("Release Blocker", systemImage: "exclamationmark.triangle.fill")
//////////////                        .font(.caption.weight(.semibold))
//////////////                        .foregroundStyle(.red)
//////////////                }
//////////////
//////////////                Button {
//////////////                    viewModel.toggleCompletion(for: liveHeuristic)
//////////////                } label: {
//////////////                    Label(
//////////////                        liveHeuristic.isCompleted ? "Completed (Saved)" : "Mark Test Case Complete",
//////////////                        systemImage: liveHeuristic.isCompleted ? "checkmark.circle.fill" : "circle"
//////////////                    )
//////////////                    .foregroundStyle(liveHeuristic.isCompleted ? .green : .accentColor)
//////////////                }
//////////////            }
//////////////        }
//////////////        .navigationTitle(liveHeuristic.id)
//////////////        .navigationBarTitleDisplayMode(.inline)
//////////////    }
//////////////}
//////////////
////////////////import SwiftUI
////////////////
////////////////struct CategoryCardView: View {
////////////////    let category: String
////////////////    let count: Int
////////////////    let icon: String
////////////////    let color: Color
////////////////    
////////////////    var body: some View {
////////////////        VStack(alignment: .leading, spacing: 14) {
////////////////            HStack {
////////////////                Image(systemName: icon)
////////////////                    .font(.title3)
////////////////                    .foregroundStyle(color)
////////////////                    .frame(width: 36, height: 36)
////////////////                    .background(color.opacity(0.12))
////////////////                    .clipShape(RoundedRectangle(cornerRadius: 8))
////////////////                
////////////////                Spacer()
////////////////                
////////////////                Text("\(count)")
////////////////                    .font(.headline.monospacedDigit())
////////////////                    .foregroundStyle(.secondary)
////////////////            }
////////////////            
////////////////            Text(category)
////////////////                .font(.subheadline.bold())
////////////////                .foregroundStyle(.primary)
////////////////                .lineLimit(1)
////////////////        }
////////////////        .padding(14)
////////////////        .frame(maxWidth: .infinity, alignment: .leading)
////////////////        .background(Color(.secondarySystemGroupedBackground))
////////////////        .clipShape(RoundedRectangle(cornerRadius: 14))
////////////////    }
////////////////}
////////////////
////////////////struct TestHeuristicRowView: View {
////////////////    let item: TestHeuristic
////////////////    var showCategoryBadge: Bool = false
////////////////    
////////////////    var body: some View {
////////////////        HStack(alignment: .center, spacing: 12) {
////////////////            VStack(alignment: .leading, spacing: 6) {
////////////////                HStack(spacing: 8) {
////////////////                    Text(item.code)
////////////////                        .font(.caption.monospaced().weight(.semibold))
////////////////                        .foregroundStyle(.secondary)
////////////////                    
////////////////                    if showCategoryBadge {
////////////////                        Text(item.category)
////////////////                            .font(.caption2.weight(.semibold))
////////////////                            .padding(.horizontal, 7)
////////////////                            .padding(.vertical, 2)
////////////////                            .background(Color.accentColor.opacity(0.12))
////////////////                            .foregroundStyle(Color.accentColor)
////////////////                            .clipShape(Capsule())
////////////////                    }
////////////////                }
////////////////                
////////////////                Text(item.title)
////////////////                    .font(.subheadline.weight(.medium))
////////////////                    .foregroundStyle(.primary)
////////////////                    .lineLimit(2)
////////////////                    .multilineTextAlignment(.leading)
////////////////            }
////////////////            
////////////////            Spacer(minLength: 8)
////////////////            
////////////////            Image(systemName: "chevron.right")
////////////////                .font(.caption.weight(.semibold))
////////////////                .foregroundStyle(.tertiary)
////////////////        }
////////////////        .padding(14)
////////////////        .background(Color(.secondarySystemGroupedBackground))
////////////////        .clipShape(RoundedRectangle(cornerRadius: 12))
////////////////    }
////////////////}
////////////////
////////////////struct TestHeuristicDetailView: View {
////////////////    let heuristic: TestHeuristic
////////////////    
////////////////    var body: some View {
////////////////        List {
////////////////            Section {
////////////////                VStack(alignment: .leading, spacing: 8) {
////////////////                    HStack {
////////////////                        Text(heuristic.code)
////////////////                            .font(.caption.monospaced().bold())
////////////////                            .foregroundStyle(Color.accentColor)
////////////////                        Text("•")
////////////////                            .foregroundStyle(.secondary)
////////////////                        Text(heuristic.category)
////////////////                            .font(.caption.weight(.medium))
////////////////                            .foregroundStyle(.secondary)
////////////////                    }
////////////////                    
////////////////                    Text(heuristic.title)
////////////////                        .font(.headline)
////////////////                }
////////////////                .padding(.vertical, 4)
////////////////            }
////////////////            
////////////////            Section("Subcategory") {
////////////////                Text(heuristic.subcategory)
////////////////                    .font(.subheadline)
////////////////            }
////////////////            
////////////////            Section("Severity") {
////////////////                Text(heuristic.severity.rawValue)
////////////////                    .font(.subheadline)
////////////////            }
////////////////            
////////////////            Section("Description") {
////////////////                Text(heuristic.description)
////////////////                    .font(.subheadline)
////////////////            }
////////////////            
////////////////            Section("How to Break It") {
////////////////                Text(heuristic.howToBreakIt)
////////////////                    .font(.subheadline)
////////////////            }
////////////////            
////////////////            Section("Expected Result") {
////////////////                Text(heuristic.expectedResult)
////////////////                    .font(.subheadline)
////////////////            }
////////////////        }
////////////////        .navigationTitle(heuristic.code)
////////////////        .navigationBarTitleDisplayMode(.inline)
////////////////    }
////////////////}
