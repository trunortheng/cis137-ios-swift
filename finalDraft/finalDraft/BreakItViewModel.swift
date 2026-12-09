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




//import Foundation
//import SwiftUI
//import Combine
//
//enum QuickChipFilter: String, CaseIterable, Identifiable {
//    case all = "All"
//    case criticalHigh = "Critical & High"
//    case edgeCase = "Edge Cases"
//    case completed = "Completed"
//    case saved = "Release Run"
//
//    var id: String { rawValue }
//}
//
//class BreakItViewModel: ObservableObject {
//    @Published var allTestCases: [TestHeuristic] = []
//    @Published var searchQuery: String = ""
//    @Published var selectedQuickChip: QuickChipFilter = .all
//    @Published var selectedSubcategory: String? = nil
//    @Published var collapsedSections: Set<String> = []
//
//    private let completedIDsKey = "BreakIt_CompletedTestCaseIDs"
//    private let savedIDsKey = "BreakIt_SavedReleaseRunIDs"
//
//    init() {
//        loadTestLibrary()
//        restorePersistedStates()
//    }
//
//    var mobileCases: [TestHeuristic] {
//        allTestCases.filter { $0.isMobile }
//    }
//
//    var webCases: [TestHeuristic] {
//        allTestCases.filter { $0.isWeb }
//    }
//
//    var savedCases: [TestHeuristic] {
//        allTestCases.filter { $0.isSaved }
//    }
//
//    var completedCases: [TestHeuristic] {
//        allTestCases.filter { $0.isCompleted }
//    }
//
//    var searchMatches: [TestHeuristic] {
//        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
//        let chipFiltered = allTestCases.filter { item in
//            switch selectedQuickChip {
//            case .all:
//                return true
//            case .criticalHigh:
//                return item.severity == .critical || item.severity == .high
//            case .edgeCase:
//                return item.tier.localizedCaseInsensitiveContains("edge") ||
//                       item.technique.localizedCaseInsensitiveContains("boundary") ||
//                       item.technique.localizedCaseInsensitiveContains("owasp")
//            case .completed:
//                return item.isCompleted
//            case .saved:
//                return item.isSaved
//            }
//        }
//
//        guard !trimmed.isEmpty else {
//            return selectedQuickChip == .all ? [] : chipFiltered
//        }
//
//        let q = trimmed.lowercased()
//        return chipFiltered.filter { h in
//            h.title.lowercased().contains(q) ||
//            h.id.lowercased().contains(q) ||
//            h.platform.lowercased().contains(q) ||
//            h.domain.lowercased().contains(q) ||
//            h.tier.lowercased().contains(q) ||
//            h.technique.lowercased().contains(q) ||
//            h.howToBreakIt.lowercased().contains(q)
//        }
//    }
//
//    func cases(forPlatform platformTab: String?, localSearch: String = "") -> [TestHeuristic] {
//        let trimmed = localSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//
//        return allTestCases.filter { item in
//            let matchesPlatform: Bool
//            switch platformTab {
//            case "Mobile":
//                matchesPlatform = item.isMobile
//            case "Web":
//                matchesPlatform = item.isWeb
//            case "Saved":
//                matchesPlatform = item.isSaved
//            default:
//                matchesPlatform = true
//            }
//
//            let matchesSub = selectedSubcategory == nil || selectedSubcategory == "All" || item.tier == selectedSubcategory
//            let matchesQuery = trimmed.isEmpty ||
//                item.title.lowercased().contains(trimmed) ||
//                item.id.lowercased().contains(trimmed) ||
//                item.domain.lowercased().contains(trimmed) ||
//                item.tier.lowercased().contains(trimmed) ||
//                item.technique.lowercased().contains(trimmed)
//
//            return matchesPlatform && matchesSub && matchesQuery
//        }
//    }
//
//    func toggleCompletion(for heuristic: TestHeuristic) {
//        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
//        allTestCases[idx].toggleCompletion()
//        savePersistedStates()
//    }
//
//    func toggleSaved(for heuristic: TestHeuristic) {
//        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
//        allTestCases[idx].toggleSaved()
//        savePersistedStates()
//    }
//
//    func setSavedForPlatform(_ platform: String, saved: Bool) {
//        for idx in allTestCases.indices {
//            let matches: Bool
//            switch platform {
//            case "Mobile":
//                matches = allTestCases[idx].isMobile
//            case "Web":
//                matches = allTestCases[idx].isWeb
//            case "Saved":
//                matches = true
//            default:
//                matches = false
//            }
//
//            if matches {
//                allTestCases[idx].isSaved = saved
//            }
//        }
//        savePersistedStates()
//    }
//
//    func setSavedForDomain(_ domain: String, platform: String?, saved: Bool) {
//        for idx in allTestCases.indices {
//            guard allTestCases[idx].domain == domain else { continue }
//
//            let matchesPlatform: Bool
//            switch platform {
//            case "Mobile":
//                matchesPlatform = allTestCases[idx].isMobile
//            case "Web":
//                matchesPlatform = allTestCases[idx].isWeb
//            default:
//                matchesPlatform = true
//            }
//
//            if matchesPlatform {
//                allTestCases[idx].isSaved = saved
//            }
//        }
//        savePersistedStates()
//    }
//
//    func isAllSavedForPlatform(_ platform: String) -> Bool {
//        let subset: [TestHeuristic]
//        switch platform {
//        case "Mobile":
//            subset = mobileCases
//        case "Web":
//            subset = webCases
//        default:
//            subset = savedCases
//        }
//        return !subset.isEmpty && subset.allSatisfy { $0.isSaved }
//    }
//
//    func isAllSavedForDomain(_ domain: String, platform: String?) -> Bool {
//        let subset = allTestCases.filter { item in
//            guard item.domain == domain else { return false }
//            switch platform {
//            case "Mobile": return item.isMobile
//            case "Web": return item.isWeb
//            default: return true
//            }
//        }
//        return !subset.isEmpty && subset.allSatisfy { $0.isSaved }
//    }
//
//    func resetAllCompletions() {
//        for idx in allTestCases.indices {
//            allTestCases[idx].isCompleted = false
//        }
//        savePersistedStates()
//    }
//
//    func generateReleaseRunReport() -> String {
//        let targetCases = savedCases.isEmpty ? completedCases : savedCases
//        let passedCount = targetCases.filter { $0.isCompleted }.count
//        var lines: [String] = [
//            "BREAK IT! — QA RELEASE VERIFICATION REPORT",
//            "Total Cases Evaluated: \(targetCases.count) | Passed: \(passedCount)",
//            "--------------------------------------------------"
//        ]
//
//        if targetCases.isEmpty {
//            lines.append("No test cases currently saved in Release Run or marked passed.")
//        } else {
//            for item in targetCases {
//                let status = item.isCompleted ? "[PASS]" : "[OPEN]"
//                lines.append("\(status) \(item.id) (\(item.platform) • \(item.severity.rawValue)) — \(item.title)")
//            }
//        }
//        return lines.joined(separator: "\n")
//    }
//
//    func toggleSection(_ section: String) {
//        if collapsedSections.contains(section) {
//            collapsedSections.remove(section)
//        } else {
//            collapsedSections.insert(section)
//        }
//    }
//
//    private func savePersistedStates() {
//        let completedIDs = allTestCases.filter { $0.isCompleted }.map { $0.id }
//        let savedIDs = allTestCases.filter { $0.isSaved }.map { $0.id }
//        UserDefaults.standard.set(completedIDs, forKey: completedIDsKey)
//        UserDefaults.standard.set(savedIDs, forKey: savedIDsKey)
//    }
//
//    private func restorePersistedStates() {
//        let savedCompleted = Set(UserDefaults.standard.stringArray(forKey: completedIDsKey) ?? [])
//        let savedBookmarks = Set(UserDefaults.standard.stringArray(forKey: savedIDsKey) ?? [])
//        guard !savedCompleted.isEmpty || !savedBookmarks.isEmpty else { return }
//
//        for idx in allTestCases.indices {
//            if savedCompleted.contains(allTestCases[idx].id) {
//                allTestCases[idx].isCompleted = true
//            }
//            if savedBookmarks.contains(allTestCases[idx].id) {
//                allTestCases[idx].isSaved = true
//            }
//        }
//    }
//
//    private func loadTestLibrary() {
//        if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
//           let data = try? Data(contentsOf: url),
//           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
//            self.allTestCases = decoded
//            return
//        }
//
//        let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
//        if let data = try? Data(contentsOf: localPath),
//           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
//            self.allTestCases = decoded
//            return
//        }
//
//        self.allTestCases = [
//            TestHeuristic(
//                id: "ISTQB-AUTH-001",
//                title: "OAuth 2.0 PKCE Authorization Code Interception",
//                platform: "Mobile",
//                domain: "Auth & Identity",
//                tier: "Edge Case",
//                technique: "OWASP Security Heuristic",
//                severity: .critical,
//                howToBreakIt: "Intercept custom URL scheme redirect URI without valid code_verifier.",
//                expectedBehavior: "Reject token exchange with HTTP 400 invalid_grant."
//            ),
//            TestHeuristic(
//                id: "ISTQB-AUTH-002",
//                title: "MFA TOTP Time-Drift Boundary Window",
//                platform: "Web",
//                domain: "Auth & Identity",
//                tier: "Edge Case",
//                technique: "Boundary Value Analysis",
//                severity: .high,
//                howToBreakIt: "Submit 6-digit TOTP codes 31s before and after clock window.",
//                expectedBehavior: "Enforce +/- 30s tolerance and block replay."
//            )
//        ]
//    }
//}
//
//
////import Foundation
////import SwiftUI
////import Combine
////
////enum QuickChipFilter: String, CaseIterable, Identifiable {
////    case all = "All"
////    case criticalHigh = "Critical & High"
////    case edgeCase = "Edge Cases"
////    case completed = "Completed"
////    case saved = "Release Run"
////
////    var id: String { rawValue }
////}
////
////class BreakItViewModel: ObservableObject {
////    @Published var allTestCases: [TestHeuristic] = []
////    @Published var searchQuery: String = ""
////    @Published var selectedQuickChip: QuickChipFilter = .all
////    @Published var selectedSubcategory: String? = nil
////    @Published var collapsedSections: Set<String> = []
////
////    private let completedIDsKey = "BreakIt_CompletedTestCaseIDs"
////    private let savedIDsKey = "BreakIt_SavedReleaseRunIDs"
////
////    init() {
////        loadTestLibrary()
////        restorePersistedStates()
////    }
////
////    var mobileCases: [TestHeuristic] {
////        allTestCases.filter { $0.isMobile }
////    }
////
////    var webCases: [TestHeuristic] {
////        allTestCases.filter { $0.isWeb }
////    }
////
////    var savedCases: [TestHeuristic] {
////        allTestCases.filter { $0.isSaved }
////    }
////
////    var searchMatches: [TestHeuristic] {
////        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
////        let chipFiltered = allTestCases.filter { item in
////            switch selectedQuickChip {
////            case .all:
////                return true
////            case .criticalHigh:
////                return item.severity == .critical || item.severity == .high
////            case .edgeCase:
////                return item.tier.localizedCaseInsensitiveContains("edge") ||
////                       item.technique.localizedCaseInsensitiveContains("boundary") ||
////                       item.technique.localizedCaseInsensitiveContains("owasp")
////            case .completed:
////                return item.isCompleted
////            case .saved:
////                return item.isSaved
////            }
////        }
////
////        guard !trimmed.isEmpty else {
////            return selectedQuickChip == .all ? [] : chipFiltered
////        }
////
////        let q = trimmed.lowercased()
////        return chipFiltered.filter { h in
////            h.title.lowercased().contains(q) ||
////            h.id.lowercased().contains(q) ||
////            h.platform.lowercased().contains(q) ||
////            h.domain.lowercased().contains(q) ||
////            h.tier.lowercased().contains(q) ||
////            h.technique.lowercased().contains(q) ||
////            h.howToBreakIt.lowercased().contains(q)
////        }
////    }
////
////    func cases(forPlatform platformTab: String?, localSearch: String = "") -> [TestHeuristic] {
////        let trimmed = localSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
////
////        return allTestCases.filter { item in
////            let matchesPlatform: Bool
////            switch platformTab {
////            case "Mobile":
////                matchesPlatform = item.isMobile
////            case "Web":
////                matchesPlatform = item.isWeb
////            case "Saved":
////                matchesPlatform = item.isSaved
////            default:
////                matchesPlatform = true
////            }
////
////            let matchesSub = selectedSubcategory == nil || selectedSubcategory == "All" || item.tier == selectedSubcategory
////            let matchesQuery = trimmed.isEmpty ||
////                item.title.lowercased().contains(trimmed) ||
////                item.id.lowercased().contains(trimmed) ||
////                item.domain.lowercased().contains(trimmed) ||
////                item.tier.lowercased().contains(trimmed) ||
////                item.technique.lowercased().contains(trimmed)
////
////            return matchesPlatform && matchesSub && matchesQuery
////        }
////    }
////
////    func toggleCompletion(for heuristic: TestHeuristic) {
////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
////        allTestCases[idx].toggleCompletion()
////        savePersistedStates()
////    }
////
////    func toggleSaved(for heuristic: TestHeuristic) {
////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
////        allTestCases[idx].toggleSaved()
////        savePersistedStates()
////    }
////
////    // MARK: - Bulk Test Plan Management
////
////    func setSavedForPlatform(_ platform: String, saved: Bool) {
////        for idx in allTestCases.indices {
////            let matches: Bool
////            switch platform {
////            case "Mobile":
////                matches = allTestCases[idx].isMobile
////            case "Web":
////                matches = allTestCases[idx].isWeb
////            case "Saved":
////                matches = true
////            default:
////                matches = false
////            }
////
////            if matches {
////                allTestCases[idx].isSaved = saved
////            }
////        }
////        savePersistedStates()
////    }
////
////    func setSavedForDomain(_ domain: String, platform: String?, saved: Bool) {
////        for idx in allTestCases.indices {
////            guard allTestCases[idx].domain == domain else { continue }
////
////            let matchesPlatform: Bool
////            switch platform {
////            case "Mobile":
////                matchesPlatform = allTestCases[idx].isMobile
////            case "Web":
////                matchesPlatform = allTestCases[idx].isWeb
////            default:
////                matchesPlatform = true
////            }
////
////            if matchesPlatform {
////                allTestCases[idx].isSaved = saved
////            }
////        }
////        savePersistedStates()
////    }
////
////    func isAllSavedForPlatform(_ platform: String) -> Bool {
////        let subset: [TestHeuristic]
////        switch platform {
////        case "Mobile":
////            subset = mobileCases
////        case "Web":
////            subset = webCases
////        default:
////            subset = savedCases
////        }
////        return !subset.isEmpty && subset.allSatisfy { $0.isSaved }
////    }
////
////    func isAllSavedForDomain(_ domain: String, platform: String?) -> Bool {
////        let subset = allTestCases.filter { item in
////            guard item.domain == domain else { return false }
////            switch platform {
////            case "Mobile": return item.isMobile
////            case "Web": return item.isWeb
////            default: return true
////            }
////        }
////        return !subset.isEmpty && subset.allSatisfy { $0.isSaved }
////    }
////
////    func toggleSection(_ section: String) {
////        if collapsedSections.contains(section) {
////            collapsedSections.remove(section)
////        } else {
////            collapsedSections.insert(section)
////        }
////    }
////
////    private func savePersistedStates() {
////        let completedIDs = allTestCases.filter { $0.isCompleted }.map { $0.id }
////        let savedIDs = allTestCases.filter { $0.isSaved }.map { $0.id }
////        UserDefaults.standard.set(completedIDs, forKey: completedIDsKey)
////        UserDefaults.standard.set(savedIDs, forKey: savedIDsKey)
////    }
////
////    private func restorePersistedStates() {
////        let savedCompleted = Set(UserDefaults.standard.stringArray(forKey: completedIDsKey) ?? [])
////        let savedBookmarks = Set(UserDefaults.standard.stringArray(forKey: savedIDsKey) ?? [])
////        guard !savedCompleted.isEmpty || !savedBookmarks.isEmpty else { return }
////
////        for idx in allTestCases.indices {
////            if savedCompleted.contains(allTestCases[idx].id) {
////                allTestCases[idx].isCompleted = true
////            }
////            if savedBookmarks.contains(allTestCases[idx].id) {
////                allTestCases[idx].isSaved = true
////            }
////        }
////    }
////
////    private func loadTestLibrary() {
////        if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
////           let data = try? Data(contentsOf: url),
////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
////            self.allTestCases = decoded
////            return
////        }
////
////        let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
////        if let data = try? Data(contentsOf: localPath),
////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
////            self.allTestCases = decoded
////            return
////        }
////
////        self.allTestCases = [
////            TestHeuristic(
////                id: "ISTQB-AUTH-001",
////                title: "OAuth 2.0 PKCE Authorization Code Interception",
////                platform: "Mobile",
////                domain: "Auth & Identity",
////                tier: "Edge Case",
////                technique: "OWASP Security Heuristic",
////                severity: .critical,
////                howToBreakIt: "Intercept custom URL scheme redirect URI without valid code_verifier.",
////                expectedBehavior: "Reject token exchange with HTTP 400 invalid_grant."
////            ),
////            TestHeuristic(
////                id: "ISTQB-AUTH-002",
////                title: "MFA TOTP Time-Drift Boundary Window",
////                platform: "Web",
////                domain: "Auth & Identity",
////                tier: "Edge Case",
////                technique: "Boundary Value Analysis",
////                severity: .high,
////                howToBreakIt: "Submit 6-digit TOTP codes 31s before and after clock window.",
////                expectedBehavior: "Enforce +/- 30s tolerance and block replay."
////            )
////        ]
////    }
////}
////
////
////
////
////
//////import Foundation
//////import SwiftUI
//////import Combine
//////
//////enum QuickChipFilter: String, CaseIterable, Identifiable {
//////    case all = "All"
//////    case criticalHigh = "Critical & High"
//////    case edgeCase = "Edge Cases"
//////    case completed = "Completed"
//////    case saved = "Release Run"
//////
//////    var id: String { rawValue }
//////}
//////
//////class BreakItViewModel: ObservableObject {
//////    @Published var allTestCases: [TestHeuristic] = []
//////    @Published var searchQuery: String = ""
//////    @Published var selectedQuickChip: QuickChipFilter = .all
//////    @Published var selectedSubcategory: String? = nil
//////    @Published var collapsedSections: Set<String> = []
//////
//////    private let completedIDsKey = "BreakIt_CompletedTestCaseIDs"
//////    private let savedIDsKey = "BreakIt_SavedReleaseRunIDs"
//////
//////    init() {
//////        loadTestLibrary()
//////        restorePersistedStates()
//////    }
//////
//////    var mobileCases: [TestHeuristic] {
//////        allTestCases.filter { $0.isMobile }
//////    }
//////
//////    var webCases: [TestHeuristic] {
//////        allTestCases.filter { $0.isWeb }
//////    }
//////
//////    var savedCases: [TestHeuristic] {
//////        allTestCases.filter { $0.isSaved }
//////    }
//////
//////    var searchMatches: [TestHeuristic] {
//////        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
//////        let chipFiltered = allTestCases.filter { item in
//////            switch selectedQuickChip {
//////            case .all:
//////                return true
//////            case .criticalHigh:
//////                return item.severity == .critical || item.severity == .high
//////            case .edgeCase:
//////                return item.tier.localizedCaseInsensitiveContains("edge") ||
//////                       item.technique.localizedCaseInsensitiveContains("boundary") ||
//////                       item.technique.localizedCaseInsensitiveContains("owasp")
//////            case .completed:
//////                return item.isCompleted
//////            case .saved:
//////                return item.isSaved
//////            }
//////        }
//////
//////        guard !trimmed.isEmpty else {
//////            return selectedQuickChip == .all ? [] : chipFiltered
//////        }
//////
//////        let q = trimmed.lowercased()
//////        return chipFiltered.filter { h in
//////            h.title.lowercased().contains(q) ||
//////            h.id.lowercased().contains(q) ||
//////            h.platform.lowercased().contains(q) ||
//////            h.domain.lowercased().contains(q) ||
//////            h.tier.lowercased().contains(q) ||
//////            h.technique.lowercased().contains(q) ||
//////            h.howToBreakIt.lowercased().contains(q)
//////        }
//////    }
//////
//////    func cases(forPlatform platformTab: String?, localSearch: String = "") -> [TestHeuristic] {
//////        let trimmed = localSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//////
//////        return allTestCases.filter { item in
//////            let matchesPlatform: Bool
//////            switch platformTab {
//////            case "Mobile":
//////                matchesPlatform = item.isMobile
//////            case "Web":
//////                matchesPlatform = item.isWeb
//////            case "Saved":
//////                matchesPlatform = item.isSaved
//////            default:
//////                matchesPlatform = true
//////            }
//////
//////            let matchesSub = selectedSubcategory == nil || selectedSubcategory == "All" || item.tier == selectedSubcategory
//////            let matchesQuery = trimmed.isEmpty ||
//////                item.title.lowercased().contains(trimmed) ||
//////                item.id.lowercased().contains(trimmed) ||
//////                item.domain.lowercased().contains(trimmed) ||
//////                item.tier.lowercased().contains(trimmed) ||
//////                item.technique.lowercased().contains(trimmed)
//////
//////            return matchesPlatform && matchesSub && matchesQuery
//////        }
//////    }
//////
//////    func toggleCompletion(for heuristic: TestHeuristic) {
//////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
//////        allTestCases[idx].toggleCompletion()
//////        savePersistedStates()
//////    }
//////
//////    func toggleSaved(for heuristic: TestHeuristic) {
//////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
//////        allTestCases[idx].toggleSaved()
//////        savePersistedStates()
//////    }
//////
//////    func toggleSection(_ section: String) {
//////        if collapsedSections.contains(section) {
//////            collapsedSections.remove(section)
//////        } else {
//////            collapsedSections.insert(section)
//////        }
//////    }
//////
//////    private func savePersistedStates() {
//////        let completedIDs = allTestCases.filter { $0.isCompleted }.map { $0.id }
//////        let savedIDs = allTestCases.filter { $0.isSaved }.map { $0.id }
//////        UserDefaults.standard.set(completedIDs, forKey: completedIDsKey)
//////        UserDefaults.standard.set(savedIDs, forKey: savedIDsKey)
//////    }
//////
//////    private func restorePersistedStates() {
//////        let savedCompleted = Set(UserDefaults.standard.stringArray(forKey: completedIDsKey) ?? [])
//////        let savedBookmarks = Set(UserDefaults.standard.stringArray(forKey: savedIDsKey) ?? [])
//////        guard !savedCompleted.isEmpty || !savedBookmarks.isEmpty else { return }
//////
//////        for idx in allTestCases.indices {
//////            if savedCompleted.contains(allTestCases[idx].id) {
//////                allTestCases[idx].isCompleted = true
//////            }
//////            if savedBookmarks.contains(allTestCases[idx].id) {
//////                allTestCases[idx].isSaved = true
//////            }
//////        }
//////    }
//////
//////    private func loadTestLibrary() {
//////        if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
//////           let data = try? Data(contentsOf: url),
//////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
//////            self.allTestCases = decoded
//////            return
//////        }
//////
//////        let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
//////        if let data = try? Data(contentsOf: localPath),
//////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
//////            self.allTestCases = decoded
//////            return
//////        }
//////
//////        self.allTestCases = [
//////            TestHeuristic(
//////                id: "ISTQB-AUTH-001",
//////                title: "OAuth 2.0 PKCE Authorization Code Interception",
//////                platform: "Mobile",
//////                domain: "Auth & Identity",
//////                tier: "Edge Case",
//////                technique: "OWASP Security Heuristic",
//////                severity: .critical,
//////                howToBreakIt: "Intercept custom URL scheme redirect URI without valid code_verifier.",
//////                expectedBehavior: "Reject token exchange with HTTP 400 invalid_grant."
//////            ),
//////            TestHeuristic(
//////                id: "ISTQB-AUTH-002",
//////                title: "MFA TOTP Time-Drift Boundary Window",
//////                platform: "Web",
//////                domain: "Auth & Identity",
//////                tier: "Edge Case",
//////                technique: "Boundary Value Analysis",
//////                severity: .high,
//////                howToBreakIt: "Submit 6-digit TOTP codes 31s before and after clock window.",
//////                expectedBehavior: "Enforce +/- 30s tolerance and block replay."
//////            )
//////        ]
//////    }
//////}
//////
//////
//////
//////
////////import Foundation
////////import SwiftUI
////////import Combine
////////
////////enum QuickChipFilter: String, CaseIterable, Identifiable {
////////    case all = "All"
////////    case criticalHigh = "Critical & High"
////////    case edgeCase = "Edge Case"
////////    case completed = "Completed"
////////    case saved = "Release Run"
////////
////////    var id: String { rawValue }
////////}
////////
////////class BreakItViewModel: ObservableObject {
////////    @Published var allTestCases: [TestHeuristic] = []
////////    @Published var searchQuery: String = ""
////////    @Published var selectedQuickChip: QuickChipFilter = .all
////////    @Published var selectedSubcategory: String? = nil
////////    @Published var collapsedSections: Set<String> = []
////////
////////    private let completedIDsKey = "BreakIt_CompletedTestCaseIDs"
////////    private let savedIDsKey = "BreakIt_SavedReleaseRunIDs"
////////
////////    init() {
////////        loadTestLibrary()
////////        restorePersistedStates()
////////    }
////////
////////    var mobileCases: [TestHeuristic] {
////////        allTestCases.filter { $0.isMobile }
////////    }
////////
////////    var webCases: [TestHeuristic] {
////////        allTestCases.filter { $0.isWeb }
////////    }
////////
////////    var savedCases: [TestHeuristic] {
////////        allTestCases.filter { $0.isSaved }
////////    }
////////
////////    var openBlockersCount: Int {
////////        allTestCases.filter { $0.isReleaseBlocker }.count
////////    }
////////
////////    var releaseReadinessPercent: Int {
////////        let totalWeight = allTestCases.reduce(0) { $0 + $1.scaleReadinessImpact() }
////////        guard totalWeight > 0 else { return 0 }
////////        let passedWeight = allTestCases
////////            .filter { $0.isCompleted }
////////            .reduce(0) { $0 + $1.scaleReadinessImpact() }
////////        return Int((Double(passedWeight) / Double(totalWeight)) * 100.0)
////////    }
////////
////////    var searchMatches: [TestHeuristic] {
////////        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
////////        let chipFiltered = allTestCases.filter { item in
////////            switch selectedQuickChip {
////////            case .all:
////////                return true
////////            case .criticalHigh:
////////                return item.severity == .critical || item.severity == .high
////////            case .edgeCase:
////////                return item.tier.localizedCaseInsensitiveContains("edge") ||
////////                       item.technique.localizedCaseInsensitiveContains("boundary") ||
////////                       item.technique.localizedCaseInsensitiveContains("owasp")
////////            case .completed:
////////                return item.isCompleted
////////            case .saved:
////////                return item.isSaved
////////            }
////////        }
////////
////////        guard !trimmed.isEmpty else {
////////            return selectedQuickChip == .all ? [] : chipFiltered
////////        }
////////
////////        let q = trimmed.lowercased()
////////        return chipFiltered.filter { h in
////////            h.title.lowercased().contains(q) ||
////////            h.id.lowercased().contains(q) ||
////////            h.platform.lowercased().contains(q) ||
////////            h.domain.lowercased().contains(q) ||
////////            h.tier.lowercased().contains(q) ||
////////            h.technique.lowercased().contains(q) ||
////////            h.howToBreakIt.lowercased().contains(q)
////////        }
////////    }
////////
////////    func cases(forPlatform platformTab: String?, localSearch: String = "") -> [TestHeuristic] {
////////        let trimmed = localSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
////////
////////        return allTestCases.filter { item in
////////            let matchesPlatform: Bool
////////            switch platformTab {
////////            case "Mobile":
////////                matchesPlatform = item.isMobile
////////            case "Web":
////////                matchesPlatform = item.isWeb
////////            case "Saved":
////////                matchesPlatform = item.isSaved
////////            default:
////////                matchesPlatform = true
////////            }
////////
////////            let matchesSub = selectedSubcategory == nil || selectedSubcategory == "All" || item.tier == selectedSubcategory
////////            let matchesQuery = trimmed.isEmpty ||
////////                item.title.lowercased().contains(trimmed) ||
////////                item.id.lowercased().contains(trimmed) ||
////////                item.domain.lowercased().contains(trimmed) ||
////////                item.tier.lowercased().contains(trimmed) ||
////////                item.technique.lowercased().contains(trimmed)
////////
////////            return matchesPlatform && matchesSub && matchesQuery
////////        }
////////    }
////////
////////    func toggleCompletion(for heuristic: TestHeuristic) {
////////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
////////        allTestCases[idx].toggleCompletion()
////////        savePersistedStates()
////////    }
////////
////////    func toggleSaved(for heuristic: TestHeuristic) {
////////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
////////        allTestCases[idx].toggleSaved()
////////        savePersistedStates()
////////    }
////////
////////    func toggleSection(_ section: String) {
////////        if collapsedSections.contains(section) {
////////            collapsedSections.remove(section)
////////        } else {
////////            collapsedSections.insert(section)
////////        }
////////    }
////////
////////    private func savePersistedStates() {
////////        let completedIDs = allTestCases.filter { $0.isCompleted }.map { $0.id }
////////        let savedIDs = allTestCases.filter { $0.isSaved }.map { $0.id }
////////        UserDefaults.standard.set(completedIDs, forKey: completedIDsKey)
////////        UserDefaults.standard.set(savedIDs, forKey: savedIDsKey)
////////    }
////////
////////    private func restorePersistedStates() {
////////        let savedCompleted = Set(UserDefaults.standard.stringArray(forKey: completedIDsKey) ?? [])
////////        let savedBookmarks = Set(UserDefaults.standard.stringArray(forKey: savedIDsKey) ?? [])
////////        guard !savedCompleted.isEmpty || !savedBookmarks.isEmpty else { return }
////////
////////        for idx in allTestCases.indices {
////////            if savedCompleted.contains(allTestCases[idx].id) {
////////                allTestCases[idx].isCompleted = true
////////            }
////////            if savedBookmarks.contains(allTestCases[idx].id) {
////////                allTestCases[idx].isSaved = true
////////            }
////////        }
////////    }
////////
////////    private func loadTestLibrary() {
////////        if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
////////           let data = try? Data(contentsOf: url),
////////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
////////            self.allTestCases = decoded
////////            return
////////        }
////////
////////        let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
////////        if let data = try? Data(contentsOf: localPath),
////////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
////////            self.allTestCases = decoded
////////            return
////////        }
////////
////////        self.allTestCases = [
////////            TestHeuristic(
////////                id: "ISTQB-AUTH-001",
////////                title: "OAuth 2.0 PKCE Authorization Code Interception",
////////                platform: "Mobile",
////////                domain: "Auth & Identity",
////////                tier: "Edge Case",
////////                technique: "OWASP Security Heuristic",
////////                severity: .critical,
////////                howToBreakIt: "Intercept custom URL scheme redirect URI without valid code_verifier.",
////////                expectedBehavior: "Reject token exchange with HTTP 400 invalid_grant."
////////            ),
////////            TestHeuristic(
////////                id: "ISTQB-AUTH-002",
////////                title: "MFA TOTP Time-Drift Boundary Window",
////////                platform: "Web",
////////                domain: "Auth & Identity",
////////                tier: "Edge Case",
////////                technique: "Boundary Value Analysis",
////////                severity: .high,
////////                howToBreakIt: "Submit 6-digit TOTP codes 31s before and after clock window.",
////////                expectedBehavior: "Enforce +/- 30s tolerance and block replay."
////////            )
////////        ]
////////    }
////////}
////////
////////
//////////import Foundation
//////////import SwiftUI
//////////import Combine
//////////
//////////enum QuickChipFilter: String, CaseIterable, Identifiable {
//////////    case all = "All"
//////////    case criticalHigh = "Critical & High"
//////////    case edgeCase = "Edge Case"
//////////    case completed = "Completed"
//////////
//////////    var id: String { rawValue }
//////////}
//////////
//////////class BreakItViewModel: ObservableObject {
//////////    @Published var allTestCases: [TestHeuristic] = []
//////////    @Published var searchQuery: String = ""
//////////    @Published var selectedQuickChip: QuickChipFilter = .all
//////////    @Published var selectedSubcategory: String? = nil
//////////    @Published var collapsedSections: Set<String> = []
//////////
//////////    private let completedIDsKey = "BreakIt_CompletedTestCaseIDs"
//////////
//////////    init() {
//////////        loadTestLibrary()
//////////        restoreCompletedStates()
//////////    }
//////////
//////////    var mobileCases: [TestHeuristic] {
//////////        allTestCases.filter { $0.isMobile }
//////////    }
//////////
//////////    var webCases: [TestHeuristic] {
//////////        allTestCases.filter { $0.isWeb }
//////////    }
//////////
//////////    var remainingRiskScore: Int {
//////////        allTestCases
//////////            .filter { !$0.isCompleted }
//////////            .reduce(0) { $0 + $1.calculateRiskScore() }
//////////    }
//////////
//////////    var searchMatches: [TestHeuristic] {
//////////        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
//////////        let chipFiltered = allTestCases.filter { item in
//////////            switch selectedQuickChip {
//////////            case .all:
//////////                return true
//////////            case .criticalHigh:
//////////                return item.severity == .critical || item.severity == .high
//////////            case .edgeCase:
//////////                return item.tier.localizedCaseInsensitiveContains("edge") ||
//////////                       item.technique.localizedCaseInsensitiveContains("boundary") ||
//////////                       item.technique.localizedCaseInsensitiveContains("owasp")
//////////            case .completed:
//////////                return item.isCompleted
//////////            }
//////////        }
//////////
//////////        guard !trimmed.isEmpty else {
//////////            return selectedQuickChip == .all ? [] : chipFiltered
//////////        }
//////////
//////////        let q = trimmed.lowercased()
//////////        return chipFiltered.filter { h in
//////////            h.title.lowercased().contains(q) ||
//////////            h.id.lowercased().contains(q) ||
//////////            h.platform.lowercased().contains(q) ||
//////////            h.domain.lowercased().contains(q) ||
//////////            h.tier.lowercased().contains(q) ||
//////////            h.technique.lowercased().contains(q) ||
//////////            h.howToBreakIt.lowercased().contains(q)
//////////        }
//////////    }
//////////
//////////    func cases(forPlatform platformTab: String?, localSearch: String = "") -> [TestHeuristic] {
//////////        let trimmed = localSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
//////////
//////////        return allTestCases.filter { item in
//////////            let matchesPlatform: Bool
//////////            switch platformTab {
//////////            case "Mobile":
//////////                matchesPlatform = item.isMobile
//////////            case "Web":
//////////                matchesPlatform = item.isWeb
//////////            default:
//////////                matchesPlatform = true
//////////            }
//////////
//////////            let matchesSub = selectedSubcategory == nil || selectedSubcategory == "All" || item.tier == selectedSubcategory
//////////            let matchesQuery = trimmed.isEmpty ||
//////////                item.title.lowercased().contains(trimmed) ||
//////////                item.id.lowercased().contains(trimmed) ||
//////////                item.domain.lowercased().contains(trimmed) ||
//////////                item.tier.lowercased().contains(trimmed) ||
//////////                item.technique.lowercased().contains(trimmed)
//////////
//////////            return matchesPlatform && matchesSub && matchesQuery
//////////        }
//////////    }
//////////
//////////    func toggleCompletion(for heuristic: TestHeuristic) {
//////////        guard let idx = allTestCases.firstIndex(where: { $0.id == heuristic.id }) else { return }
//////////        allTestCases[idx].toggleCompletion()
//////////        saveCompletedStates()
//////////    }
//////////
//////////    func toggleSection(_ section: String) {
//////////        if collapsedSections.contains(section) {
//////////            collapsedSections.remove(section)
//////////        } else {
//////////            collapsedSections.insert(section)
//////////        }
//////////    }
//////////
//////////    private func saveCompletedStates() {
//////////        let ids = allTestCases.filter { $0.isCompleted }.map { $0.id }
//////////        UserDefaults.standard.set(ids, forKey: completedIDsKey)
//////////    }
//////////
//////////    private func restoreCompletedStates() {
//////////        let saved = Set(UserDefaults.standard.stringArray(forKey: completedIDsKey) ?? [])
//////////        guard !saved.isEmpty else { return }
//////////        for idx in allTestCases.indices {
//////////            if saved.contains(allTestCases[idx].id) {
//////////                allTestCases[idx].isCompleted = true
//////////            }
//////////        }
//////////    }
//////////
//////////    private func loadTestLibrary() {
//////////        if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
//////////           let data = try? Data(contentsOf: url),
//////////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
//////////            self.allTestCases = decoded
//////////            return
//////////        }
//////////
//////////        let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
//////////        if let data = try? Data(contentsOf: localPath),
//////////           let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
//////////            self.allTestCases = decoded
//////////            return
//////////        }
//////////
//////////        self.allTestCases = [
//////////            TestHeuristic(
//////////                id: "ISTQB-AUTH-001",
//////////                title: "OAuth 2.0 PKCE Authorization Code Interception",
//////////                platform: "Mobile",
//////////                domain: "Auth & Identity",
//////////                tier: "Edge Case",
//////////                technique: "OWASP Security Heuristic",
//////////                severity: .critical,
//////////                howToBreakIt: "Intercept custom URL scheme redirect URI without valid code_verifier.",
//////////                expectedBehavior: "Reject token exchange with HTTP 400 invalid_grant."
//////////            ),
//////////            TestHeuristic(
//////////                id: "ISTQB-AUTH-002",
//////////                title: "MFA TOTP Time-Drift Boundary Window",
//////////                platform: "Web",
//////////                domain: "Auth & Identity",
//////////                tier: "Edge Case",
//////////                technique: "Boundary Value Analysis",
//////////                severity: .high,
//////////                howToBreakIt: "Submit 6-digit TOTP codes 31s before and after clock window.",
//////////                expectedBehavior: "Enforce +/- 30s tolerance and block replay."
//////////            )
//////////        ]
//////////    }
//////////}
//////////
////////////import Foundation
////////////import SwiftUI
////////////import Combine
////////////
////////////class BreakItViewModel: ObservableObject {
////////////    @Published var allTestCases: [TestHeuristic] = []
////////////    @Published var searchQuery: String = ""
////////////    @Published var selectedSubcategory: String? = nil
////////////    @Published var collapsedSections: Set<String> = []
////////////    
////////////    init() {
//////////////        loadSampleData()
////////////        loadTestLibrary()
////////////    }
////////////  
////////////    
////////////    var categorySummaries: [(category: String, count: Int, subcategoryCount: Int, icon: String, color: Color)] {
////////////            // Dynamically pull all unique domains/categories present in your JSON library
////////////            let uniqueDomains = Array(Set(allTestCases.map { $0.domain })).sorted()
////////////            
////////////            // Define a lookup for icons and colors based on domain names
////////////            let styling: [String: (icon: String, color: Color)] = [
////////////                "Auth & Identity": ("lock.shield.fill", .blue),
////////////                "Authentication": ("lock.shield.fill", .blue),
////////////                "Network & Offline": ("wifi.slash", .orange),
////////////                "UI & Layout": ("macwindow", .purple),
////////////                "Payments & Billing": ("creditcard.fill", .green),
////////////                "Performance": ("gauge.with.dots.needle.67percent", .red),
////////////                "Input Validation": ("character.cursor.ibeam", .indigo)
////////////            ]
////////////            
////////////            return uniqueDomains.map { domainName in
////////////                let matches = allTestCases.filter { $0.domain == domainName }
////////////                let count = matches.count
////////////                let subCount = Set(matches.map { $0.tier }).count
////////////                let style = styling[domainName] ?? ("folder.fill", .accentColor)
////////////                return (category: domainName, count: count, subcategoryCount: subCount, icon: style.icon, color: style.color)
////////////            }
////////////        }
//////////////    var categorySummaries: [(category: String, count: Int, subcategoryCount: Int, icon: String, color: Color)] {
//////////////        let categories: [(name: String, icon: String, color: Color)] = [
//////////////            ("Authentication", "lock.shield.fill", .blue),
//////////////            ("Network & Offline", "wifi.slash", .orange),
//////////////            ("UI & Layout", "macwindow", .purple),
//////////////            ("Payments & Billing", "creditcard.fill", .green),
//////////////            ("Performance", "gauge.with.dots.needle.67percent", .red),
//////////////            ("Input Validation", "character.cursor.ibeam", .indigo)
//////////////        ]
//////////////        
//////////////        return categories.map { cat in
//////////////            let matches = allTestCases.filter { $0.category == cat.name }
//////////////            let count = matches.count
//////////////            let subCount = Set(matches.map { $0.subcategory }).count
//////////////            return (category: cat.name, count: count, subcategoryCount: subCount, icon: cat.icon, color: cat.color)
//////////////        }
//////////////    }
////////////    
//////////////    var globalSearchResults: [TestHeuristic] {
//////////////        guard !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
//////////////            return []
//////////////        }
//////////////        let query = searchQuery.lowercased()
//////////////        return allTestCases.filter { heuristic in
//////////////            heuristic.title.lowercased().contains(query) ||
//////////////            heuristic.category.lowercased().contains(query) ||
//////////////            heuristic.subcategory.lowercased().contains(query) ||
//////////////            heuristic.description.lowercased().contains(query)
//////////////        }
//////////////    }
////////////    
////////////    var globalSearchResults: [TestHeuristic] {
////////////            let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
////////////            guard !trimmed.isEmpty else { return [] }
////////////            let query = trimmed.lowercased()
////////////            
////////////            return allTestCases.filter { heuristic in
////////////                heuristic.title.lowercased().contains(query) ||
////////////                heuristic.id.lowercased().contains(query) ||
////////////                heuristic.domain.lowercased().contains(query) ||
////////////                heuristic.tier.lowercased().contains(query) ||
////////////                heuristic.technique.lowercased().contains(query) ||
////////////                heuristic.howToBreakIt.lowercased().contains(query)
////////////            }
////////////        }
////////////    
////////////    func subcategories(for category: String?) -> [String] {
////////////        let filtered = category == nil ? allTestCases : allTestCases.filter { $0.category == category }
////////////        return Array(Set(filtered.map { $0.subcategory })).sorted()
////////////    }
////////////  
////////////    func filteredCases(for category: String?, localSearch: String = "") -> [TestHeuristic] {
////////////            return allTestCases.filter { heuristic in
////////////                let matchesCategory = (category == nil) || (category == "ALL_CASES") || (heuristic.domain == category)
////////////                let matchesSubcategory = (selectedSubcategory == nil) || (selectedSubcategory == "All") || (heuristic.tier == selectedSubcategory)
////////////                
////////////                // Check both local search bar input and global search bar query
////////////                let activeQuery = !localSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? localSearch : searchQuery
////////////                let matchesSearch: Bool
////////////                
////////////                if activeQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
////////////                    matchesSearch = true
////////////                } else {
////////////                    let query = activeQuery.lowercased()
////////////                    matchesSearch = heuristic.title.lowercased().contains(query) ||
////////////                                    heuristic.id.lowercased().contains(query) ||
////////////                                    heuristic.tier.lowercased().contains(query) ||
////////////                                    heuristic.technique.lowercased().contains(query) ||
////////////                                    heuristic.howToBreakIt.lowercased().contains(query)
////////////                }
////////////                
////////////                return matchesCategory && matchesSubcategory && matchesSearch
////////////            }
////////////        }
////////////    
//////////////    func filteredCases(for category: String?, localSearch: String = "") -> [TestHeuristic] {
//////////////            return allTestCases.filter { heuristic in
//////////////                let matchesCategory = (category == nil) || (heuristic.domain == category) || (category == "ALL_CASES")
//////////////                let matchesSubcategory = (selectedSubcategory == nil) || (selectedSubcategory == "All") || (heuristic.tier == selectedSubcategory)
//////////////                
//////////////                let queryText = !localSearch.isEmpty ? localSearch : searchQuery
//////////////                let matchesLocalSearch: Bool
//////////////                if queryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//////////////                    matchesLocalSearch = true
//////////////                } else {
//////////////                    let query = queryText.lowercased()
//////////////                    matchesLocalSearch = heuristic.title.lowercased().contains(query) ||
//////////////                                         heuristic.tier.lowercased().contains(query) ||
//////////////                                         heuristic.technique.lowercased().contains(query)
//////////////                }
//////////////                
//////////////                return matchesCategory && matchesSubcategory && matchesLocalSearch
//////////////            }
//////////////        }
////////////    
//////////////    func filteredCases(for category: String?, localSearch: String = "") -> [TestHeuristic] {
//////////////        return allTestCases.filter { heuristic in
//////////////            let matchesCategory = (category == nil) || (heuristic.category == category) || (category == "ALL_CASES")
//////////////            let matchesSubcategory = (selectedSubcategory == nil) || (selectedSubcategory == "All") || (heuristic.subcategory == selectedSubcategory)
//////////////            
//////////////            let queryText = !localSearch.isEmpty ? localSearch : searchQuery
//////////////            let matchesLocalSearch: Bool
//////////////            if queryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//////////////                matchesLocalSearch = true
//////////////            } else {
//////////////                let query = queryText.lowercased()
//////////////                matchesLocalSearch = heuristic.title.lowercased().contains(query) ||
//////////////                                     heuristic.subcategory.lowercased().contains(query) ||
//////////////                                     heuristic.description.lowercased().contains(query)
//////////////            }
//////////////            
//////////////            return matchesCategory && matchesSubcategory && matchesLocalSearch
//////////////        }
//////////////    }
////////////    
////////////    func toggleSection(_ section: String) {
////////////        if collapsedSections.contains(section) {
////////////            collapsedSections.remove(section)
////////////        } else {
////////////            collapsedSections.insert(section)
////////////        }
////////////    }
////////////    
//////////////    private func loadSampleData() {
//////////////        self.allTestCases = [
//////////////            TestHeuristic(code: "AUTH-01", title: "Token Expiration Handling", category: "Authentication", subcategory: "Tokens", description: "Verify app behavior when auth token expires mid-session.", howToBreakIt: "Revoke token on backend and perform an action.", expectedResult: "App redirects gracefully to login screen.", severity: .high),
//////////////            TestHeuristic(code: "NET-01", title: "Offline Cache Fallback", category: "Network & Offline", subcategory: "Caching", description: "Check if local data displays when network drops.", howToBreakIt: "Enable Airplane mode and launch view.", expectedResult: "Cached data displays with an offline banner.", severity: .medium),
//////////////            TestHeuristic(code: "UI-01", title: "Dynamic Type Scaling", category: "UI & Layout", subcategory: "Accessibility", description: "Ensure text layout adapts to AX5 text sizes.", howToBreakIt: "Set accessibility text size to maximum.", expectedResult: "No clipped text or overlapping views.", severity: .medium)
//////////////        ]
//////////////    }
////////////    
////////////    private func loadTestLibrary() {
////////////            // 1. Try loading from the app bundle (if added as a resource in Xcode)
////////////            if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
////////////               let data = try? Data(contentsOf: url),
////////////               let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
////////////                self.allTestCases = decoded
////////////                return
////////////            }
////////////            
////////////            // 2. Try loading directly from your local development workspace path if running locally
////////////            let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
////////////            if let data = try? Data(contentsOf: localPath),
////////////               let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
////////////                self.allTestCases = decoded
////////////                return
////////////            }
////////////            
////////////            // 3. Fallback to sample data so the screen isn't blank if the file isn't linked yet
//////////////            self.allTestCases = [
//////////////                TestHeuristic(code: "AUTH-01", title: "Token Expiration Handling", category: "Authentication", subcategory: "Tokens", description: "Verify app behavior when auth token expires mid-session.", howToBreakIt: "Revoke token on backend and perform an action.", expectedResult: "App redirects gracefully to login screen.", severity: .high),
//////////////                TestHeuristic(code: "NET-01", title: "Offline Cache Fallback", category: "Network & Offline", subcategory: "Caching", description: "Check if local data displays when network drops.", howToBreakIt: "Enable Airplane mode and launch view.", expectedResult: "Cached data displays with an offline banner.", severity: .medium),
//////////////                TestHeuristic(code: "UI-01", title: "Dynamic Type Scaling", category: "UI & Layout", subcategory: "Accessibility", description: "Ensure text layout adapts to AX5 text sizes.", howToBreakIt: "Set accessibility text size to maximum.", expectedResult: "No clipped text or overlapping views.", severity: .medium)
//////////////            ]
////////////        }
////////////    
////////////}
