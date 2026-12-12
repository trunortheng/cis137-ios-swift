import Foundation
import SwiftUI
import Combine

enum QuickChipFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case criticalHigh = "Critical & High"
    case edgeCase = "Edge Cases"
    case completed = "Completed"
    case saved = "Release Run"

    var id: String { rawValue }
}

class BreakItViewModel: ObservableObject {
    @Published var allTestCases: [TestHeuristic] = []
    @Published var searchQuery: String = ""
    @Published var selectedQuickChip: QuickChipFilter = .all
    @Published var selectedSubcategory: String? = nil
    @Published var collapsedSections: Set<String> = []

    private let completedIDsKey = "BreakIt_CompletedTestCaseIDs"
    private let savedIDsKey = "BreakIt_SavedReleaseRunIDs"

    init() {
        loadTestLibrary()
        restorePersistedStates()
    }

    var mobileCases: [TestHeuristic] {
        allTestCases.filter { $0.isMobile }
    }

    var webCases: [TestHeuristic] {
        allTestCases.filter { $0.isWeb }
    }

    var savedCases: [TestHeuristic] {
        allTestCases.filter { $0.isSaved }
    }

    var completedCases: [TestHeuristic] {
        allTestCases.filter { $0.isCompleted }
    }

    var searchMatches: [TestHeuristic] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        let chipFiltered = allTestCases.filter { item in
            switch selectedQuickChip {
            case .all:
                return true
            case .criticalHigh:
                return item.severity == .critical || item.severity == .high
            case .edgeCase:
                return item.tier.localizedCaseInsensitiveContains("edge") ||
                       item.technique.localizedCaseInsensitiveContains("boundary") ||
                       item.technique.localizedCaseInsensitiveContains("owasp")
            case .completed:
                return item.isCompleted
            case .saved:
                return item.isSaved
            }
        }

        guard !trimmed.isEmpty else {
            return selectedQuickChip == .all ? [] : chipFiltered
        }

        let q = trimmed.lowercased()
        return chipFiltered.filter { h in
            h.title.lowercased().contains(q) ||
            h.id.lowercased().contains(q) ||
            h.platform.lowercased().contains(q) ||
            h.domain.lowercased().contains(q) ||
            h.tier.lowercased().contains(q) ||
            h.technique.lowercased().contains(q) ||
            h.howToBreakIt.lowercased().contains(q)
        }
    }

    func cases(forPlatform platformTab: String?, localSearch: String = "") -> [TestHeuristic] {
        let trimmed = localSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        return allTestCases.filter { item in
            let matchesPlatform: Bool
            switch platformTab {
            case "Mobile":
                matchesPlatform = item.isMobile
            case "Web":
                matchesPlatform = item.isWeb
            case "Saved":
                matchesPlatform = item.isSaved
            default:
                matchesPlatform = true
            }

            let matchesSub = selectedSubcategory == nil || selectedSubcategory == "All" || item.tier == selectedSubcategory
            let matchesQuery = trimmed.isEmpty ||
                item.title.lowercased().contains(trimmed) ||
                item.id.lowercased().contains(trimmed) ||
                item.domain.lowercased().contains(trimmed) ||
                item.tier.lowercased().contains(trimmed) ||
                item.technique.lowercased().contains(trimmed)

            return matchesPlatform && matchesSub && matchesQuery
        }
    }

    func toggleCompletion(for heuristic: TestHeuristic) {
        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
        allTestCases[idx].toggleCompletion()
        savePersistedStates()
    }

    func toggleSaved(for heuristic: TestHeuristic) {
        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
        allTestCases[idx].toggleSaved()
        savePersistedStates()
    }

    func setSavedForPlatform(_ platform: String, saved: Bool) {
        for idx in allTestCases.indices {
            let matches: Bool
            switch platform {
            case "Mobile":
                matches = allTestCases[idx].isMobile
            case "Web":
                matches = allTestCases[idx].isWeb
            case "Saved":
                matches = true
            default:
                matches = false
            }

            if matches {
                allTestCases[idx].isSaved = saved
            }
        }
        savePersistedStates()
    }

    func setSavedForDomain(_ domain: String, platform: String?, saved: Bool) {
        for idx in allTestCases.indices {
            guard allTestCases[idx].domain == domain else { continue }

            let matchesPlatform: Bool
            switch platform {
            case "Mobile":
                matchesPlatform = allTestCases[idx].isMobile
            case "Web":
                matchesPlatform = allTestCases[idx].isWeb
            default:
                matchesPlatform = true
            }

            if matchesPlatform {
                allTestCases[idx].isSaved = saved
            }
        }
        savePersistedStates()
    }

    func isAllSavedForPlatform(_ platform: String) -> Bool {
        let subset: [TestHeuristic]
        switch platform {
        case "Mobile":
            subset = mobileCases
        case "Web":
            subset = webCases
        default:
            subset = savedCases
        }
        return !subset.isEmpty && subset.allSatisfy { $0.isSaved }
    }

    func isAllSavedForDomain(_ domain: String, platform: String?) -> Bool {
        let subset = allTestCases.filter { item in
            guard item.domain == domain else { return false }
            switch platform {
            case "Mobile": return item.isMobile
            case "Web": return item.isWeb
            default: return true
            }
        }
        return !subset.isEmpty && subset.allSatisfy { $0.isSaved }
    }

    func resetAllCompletions() {
        for idx in allTestCases.indices {
            allTestCases[idx].isCompleted = false
        }
        savePersistedStates()
    }

    func generateReleaseRunReport() -> String {
        let targetCases = savedCases.isEmpty ? completedCases : savedCases
        let passedCount = targetCases.filter { $0.isCompleted }.count
        var lines: [String] = [
            "BREAK IT! — QA RELEASE VERIFICATION REPORT",
            "Total Cases Evaluated: \(targetCases.count) | Passed: \(passedCount)",
            "--------------------------------------------------"
        ]

        if targetCases.isEmpty {
            lines.append("No test cases currently saved in Release Run or marked passed.")
        } else {
            for item in targetCases {
                let status = item.isCompleted ? "[PASS]" : "[OPEN]"
                lines.append("\(status) \(item.id) (\(item.platform) • \(item.severity.rawValue)) — \(item.title)")
            }
        }
        return lines.joined(separator: "\n")
    }

    func toggleSection(_ section: String) {
        if collapsedSections.contains(section) {
            collapsedSections.remove(section)
        } else {
            collapsedSections.insert(section)
        }
    }

    private func savePersistedStates() {
        let completedIDs = allTestCases.filter { $0.isCompleted }.map { $0.id }
        let savedIDs = allTestCases.filter { $0.isSaved }.map { $0.id }
        UserDefaults.standard.set(completedIDs, forKey: completedIDsKey)
        UserDefaults.standard.set(savedIDs, forKey: savedIDsKey)
    }

    private func restorePersistedStates() {
        let savedCompleted = Set(UserDefaults.standard.stringArray(forKey: completedIDsKey) ?? [])
        let savedBookmarks = Set(UserDefaults.standard.stringArray(forKey: savedIDsKey) ?? [])
        guard !savedCompleted.isEmpty || !savedBookmarks.isEmpty else { return }

        for idx in allTestCases.indices {
            if savedCompleted.contains(allTestCases[idx].id) {
                allTestCases[idx].isCompleted = true
            }
            if savedBookmarks.contains(allTestCases[idx].id) {
                allTestCases[idx].isSaved = true
            }
        }
    }

    private func loadTestLibrary() {
        if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
            self.allTestCases = decoded
            return
        }

        let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
        if let data = try? Data(contentsOf: localPath),
           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
            self.allTestCases = decoded
            return
        }

        self.allTestCases = [
            TestHeuristic(
                id: "ISTQB-AUTH-001",
                title: "OAuth 2.0 PKCE Authorization Code Interception",
                platform: "Mobile",
                domain: "Auth & Identity",
                tier: "Edge Case",
                technique: "OWASP Security Heuristic",
                severity: .critical,
                howToBreakIt: "Intercept custom URL scheme redirect URI without valid code_verifier.",
                expectedBehavior: "Reject token exchange with HTTP 400 invalid_grant."
            ),
            TestHeuristic(
                id: "ISTQB-AUTH-002",
                title: "MFA TOTP Time-Drift Boundary Window",
                platform: "Web",
                domain: "Auth & Identity",
                tier: "Edge Case",
                technique: "Boundary Value Analysis",
                severity: .high,
                howToBreakIt: "Submit 6-digit TOTP codes 31s before and after clock window.",
                expectedBehavior: "Enforce +/- 30s tolerance and block replay."
            )
        ]
    }
}
