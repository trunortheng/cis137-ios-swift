import Foundation
import SwiftUI
import Combine

class BreakItViewModel: ObservableObject {
    @Published var allTestCases: [TestHeuristic] = []
    @Published var searchQuery: String = ""
    @Published var selectedSubcategory: String? = nil
    @Published var collapsedSections: Set<String> = []
    
    init() {
//        loadSampleData()
        loadTestLibrary()
    }
  
    
    var categorySummaries: [(category: String, count: Int, subcategoryCount: Int, icon: String, color: Color)] {
            // Dynamically pull all unique domains/categories present in your JSON library
            let uniqueDomains = Array(Set(allTestCases.map { $0.domain })).sorted()
            
            // Define a lookup for icons and colors based on domain names
            let styling: [String: (icon: String, color: Color)] = [
                "Auth & Identity": ("lock.shield.fill", .blue),
                "Authentication": ("lock.shield.fill", .blue),
                "Network & Offline": ("wifi.slash", .orange),
                "UI & Layout": ("macwindow", .purple),
                "Payments & Billing": ("creditcard.fill", .green),
                "Performance": ("gauge.with.dots.needle.67percent", .red),
                "Input Validation": ("character.cursor.ibeam", .indigo)
            ]
            
            return uniqueDomains.map { domainName in
                let matches = allTestCases.filter { $0.domain == domainName }
                let count = matches.count
                let subCount = Set(matches.map { $0.tier }).count
                let style = styling[domainName] ?? ("folder.fill", .accentColor)
                return (category: domainName, count: count, subcategoryCount: subCount, icon: style.icon, color: style.color)
            }
        }
//    var categorySummaries: [(category: String, count: Int, subcategoryCount: Int, icon: String, color: Color)] {
//        let categories: [(name: String, icon: String, color: Color)] = [
//            ("Authentication", "lock.shield.fill", .blue),
//            ("Network & Offline", "wifi.slash", .orange),
//            ("UI & Layout", "macwindow", .purple),
//            ("Payments & Billing", "creditcard.fill", .green),
//            ("Performance", "gauge.with.dots.needle.67percent", .red),
//            ("Input Validation", "character.cursor.ibeam", .indigo)
//        ]
//        
//        return categories.map { cat in
//            let matches = allTestCases.filter { $0.category == cat.name }
//            let count = matches.count
//            let subCount = Set(matches.map { $0.subcategory }).count
//            return (category: cat.name, count: count, subcategoryCount: subCount, icon: cat.icon, color: cat.color)
//        }
//    }
    
//    var globalSearchResults: [TestHeuristic] {
//        guard !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
//            return []
//        }
//        let query = searchQuery.lowercased()
//        return allTestCases.filter { heuristic in
//            heuristic.title.lowercased().contains(query) ||
//            heuristic.category.lowercased().contains(query) ||
//            heuristic.subcategory.lowercased().contains(query) ||
//            heuristic.description.lowercased().contains(query)
//        }
//    }
    
    var globalSearchResults: [TestHeuristic] {
            let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { return [] }
            let query = trimmed.lowercased()
            
            return allTestCases.filter { heuristic in
                heuristic.title.lowercased().contains(query) ||
                heuristic.id.lowercased().contains(query) ||
                heuristic.domain.lowercased().contains(query) ||
                heuristic.tier.lowercased().contains(query) ||
                heuristic.technique.lowercased().contains(query) ||
                heuristic.howToBreakIt.lowercased().contains(query)
            }
        }
    
    func subcategories(for category: String?) -> [String] {
        let filtered = category == nil ? allTestCases : allTestCases.filter { $0.category == category }
        return Array(Set(filtered.map { $0.subcategory })).sorted()
    }
  
    func filteredCases(for category: String?, localSearch: String = "") -> [TestHeuristic] {
            return allTestCases.filter { heuristic in
                let matchesCategory = (category == nil) || (category == "ALL_CASES") || (heuristic.domain == category)
                let matchesSubcategory = (selectedSubcategory == nil) || (selectedSubcategory == "All") || (heuristic.tier == selectedSubcategory)
                
                // Check both local search bar input and global search bar query
                let activeQuery = !localSearch.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? localSearch : searchQuery
                let matchesSearch: Bool
                
                if activeQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    matchesSearch = true
                } else {
                    let query = activeQuery.lowercased()
                    matchesSearch = heuristic.title.lowercased().contains(query) ||
                                    heuristic.id.lowercased().contains(query) ||
                                    heuristic.tier.lowercased().contains(query) ||
                                    heuristic.technique.lowercased().contains(query) ||
                                    heuristic.howToBreakIt.lowercased().contains(query)
                }
                
                return matchesCategory && matchesSubcategory && matchesSearch
            }
        }
    
//    func filteredCases(for category: String?, localSearch: String = "") -> [TestHeuristic] {
//            return allTestCases.filter { heuristic in
//                let matchesCategory = (category == nil) || (heuristic.domain == category) || (category == "ALL_CASES")
//                let matchesSubcategory = (selectedSubcategory == nil) || (selectedSubcategory == "All") || (heuristic.tier == selectedSubcategory)
//                
//                let queryText = !localSearch.isEmpty ? localSearch : searchQuery
//                let matchesLocalSearch: Bool
//                if queryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//                    matchesLocalSearch = true
//                } else {
//                    let query = queryText.lowercased()
//                    matchesLocalSearch = heuristic.title.lowercased().contains(query) ||
//                                         heuristic.tier.lowercased().contains(query) ||
//                                         heuristic.technique.lowercased().contains(query)
//                }
//                
//                return matchesCategory && matchesSubcategory && matchesLocalSearch
//            }
//        }
    
//    func filteredCases(for category: String?, localSearch: String = "") -> [TestHeuristic] {
//        return allTestCases.filter { heuristic in
//            let matchesCategory = (category == nil) || (heuristic.category == category) || (category == "ALL_CASES")
//            let matchesSubcategory = (selectedSubcategory == nil) || (selectedSubcategory == "All") || (heuristic.subcategory == selectedSubcategory)
//            
//            let queryText = !localSearch.isEmpty ? localSearch : searchQuery
//            let matchesLocalSearch: Bool
//            if queryText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//                matchesLocalSearch = true
//            } else {
//                let query = queryText.lowercased()
//                matchesLocalSearch = heuristic.title.lowercased().contains(query) ||
//                                     heuristic.subcategory.lowercased().contains(query) ||
//                                     heuristic.description.lowercased().contains(query)
//            }
//            
//            return matchesCategory && matchesSubcategory && matchesLocalSearch
//        }
//    }
    
    func toggleSection(_ section: String) {
        if collapsedSections.contains(section) {
            collapsedSections.remove(section)
        } else {
            collapsedSections.insert(section)
        }
    }
    
//    private func loadSampleData() {
//        self.allTestCases = [
//            TestHeuristic(code: "AUTH-01", title: "Token Expiration Handling", category: "Authentication", subcategory: "Tokens", description: "Verify app behavior when auth token expires mid-session.", howToBreakIt: "Revoke token on backend and perform an action.", expectedResult: "App redirects gracefully to login screen.", severity: .high),
//            TestHeuristic(code: "NET-01", title: "Offline Cache Fallback", category: "Network & Offline", subcategory: "Caching", description: "Check if local data displays when network drops.", howToBreakIt: "Enable Airplane mode and launch view.", expectedResult: "Cached data displays with an offline banner.", severity: .medium),
//            TestHeuristic(code: "UI-01", title: "Dynamic Type Scaling", category: "UI & Layout", subcategory: "Accessibility", description: "Ensure text layout adapts to AX5 text sizes.", howToBreakIt: "Set accessibility text size to maximum.", expectedResult: "No clipped text or overlapping views.", severity: .medium)
//        ]
//    }
    
    private func loadTestLibrary() {
            // 1. Try loading from the app bundle (if added as a resource in Xcode)
            if let url = Bundle.main.url(forResource: "test_library", withExtension: "json"),
               let data = try? Data(contentsOf: url),
               let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
                self.allTestCases = decoded
                return
            }
            
            // 2. Try loading directly from your local development workspace path if running locally
            let localPath = URL(fileURLWithPath: "/Users/cisstudent/cis137_ios/cis137-ios-swift/test_library.json")
            if let data = try? Data(contentsOf: localPath),
               let decoded = try? JSONDecoder().decode([TestHeuristic].self, from: data) {
                self.allTestCases = decoded
                return
            }
            
            // 3. Fallback to sample data so the screen isn't blank if the file isn't linked yet
//            self.allTestCases = [
//                TestHeuristic(code: "AUTH-01", title: "Token Expiration Handling", category: "Authentication", subcategory: "Tokens", description: "Verify app behavior when auth token expires mid-session.", howToBreakIt: "Revoke token on backend and perform an action.", expectedResult: "App redirects gracefully to login screen.", severity: .high),
//                TestHeuristic(code: "NET-01", title: "Offline Cache Fallback", category: "Network & Offline", subcategory: "Caching", description: "Check if local data displays when network drops.", howToBreakIt: "Enable Airplane mode and launch view.", expectedResult: "Cached data displays with an offline banner.", severity: .medium),
//                TestHeuristic(code: "UI-01", title: "Dynamic Type Scaling", category: "UI & Layout", subcategory: "Accessibility", description: "Ensure text layout adapts to AX5 text sizes.", howToBreakIt: "Set accessibility text size to maximum.", expectedResult: "No clipped text or overlapping views.", severity: .medium)
//            ]
        }
    
}
