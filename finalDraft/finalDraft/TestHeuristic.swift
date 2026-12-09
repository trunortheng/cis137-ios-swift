import Foundation

enum SeverityLevel: String, Codable, CaseIterable, Hashable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"

    var riskWeight: Int {
        switch self {
        case .low: return 1
        case .medium: return 2
        case .high: return 3
        case .critical: return 4
        }
    }
}

struct TestHeuristic: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let platform: String
    let domain: String
    let tier: String
    let technique: String
    let severity: SeverityLevel
    let howToBreakIt: String
    let expectedBehavior: String
    var isCompleted: Bool
    var isSaved: Bool

    var code: String { id }
    var category: String { domain }
    var subcategory: String { tier }
    var description: String { technique }
    var expectedResult: String { expectedBehavior }

    var isMobile: Bool {
        platform.localizedCaseInsensitiveContains("mobile") ||
        platform.localizedCaseInsensitiveContains("ios") ||
        platform.localizedCaseInsensitiveContains("android")
    }

    var isWeb: Bool {
        platform.localizedCaseInsensitiveContains("web") ||
        platform.localizedCaseInsensitiveContains("browser")
    }

    var isReleaseBlocker: Bool {
        (severity == .critical || severity == .high) && !isCompleted
    }

    /// Parses raw break instructions into ordered, readable execution steps.
    var breakSteps: [String] {
        let raw = howToBreakIt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return ["Execute test heuristic against target flow."] }

        let lineSplit = raw
            .components(separatedBy: CharacterSet(charactersIn: "\n;"))
            .map { cleanStepPrefix($0) }
            .filter { !$0.isEmpty }

        if lineSplit.count > 1 {
            return lineSplit
        }

        let sentenceSplit = raw
            .components(separatedBy: ". ")
            .map { cleanStepPrefix($0) }
            .filter { !$0.isEmpty }

        if sentenceSplit.count > 1 {
            return sentenceSplit.map { $0.hasSuffix(".") ? $0 : $0 + "." }
        }

        return [cleanStepPrefix(raw)]
    }

    private func cleanStepPrefix(_ text: String) -> String {
        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        while let first = s.first, first.isNumber || first == "." || first == ")" || first == "-" || first == "•" || first == " " {
            if first.isNumber || first == "-" || first == "•" {
                s.removeFirst()
                while let next = s.first, next.isNumber || next == "." || next == ")" || next == " " {
                    s.removeFirst()
                }
            } else {
                break
            }
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func calculateRiskScore() -> Int {
        let multiplier = (isMobile || isWeb) ? 2 : 1
        return severity.riskWeight * multiplier
    }

    func scaleReadinessImpact() -> Int {
        switch severity {
        case .critical: return 10
        case .high: return 6
        case .medium: return 3
        case .low: return 1
        }
    }

    mutating func toggleCompletion() {
        isCompleted.toggle()
    }

    mutating func toggleSaved() {
        isSaved.toggle()
    }

    init(
        id: String = UUID().uuidString,
        title: String,
        platform: String = "Mobile",
        domain: String = "General",
        tier: String = "Standard",
        technique: String = "",
        severity: SeverityLevel = .medium,
        howToBreakIt: String = "",
        expectedBehavior: String = "",
        isCompleted: Bool = false,
        isSaved: Bool = false
    ) {
        self.id = id
        self.title = title
        self.platform = platform
        self.domain = domain
        self.tier = tier
        self.technique = technique
        self.severity = severity
        self.howToBreakIt = howToBreakIt
        self.expectedBehavior = expectedBehavior
        self.isCompleted = isCompleted
        self.isSaved = isSaved
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.platform = try container.decodeIfPresent(String.self, forKey: .platform) ?? "General"
        self.domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? "General"
        self.tier = try container.decodeIfPresent(String.self, forKey: .tier) ?? "Standard"
        self.technique = try container.decodeIfPresent(String.self, forKey: .technique) ?? ""

        let severityString = try container.decodeIfPresent(String.self, forKey: .severity) ?? "Medium"
        self.severity = SeverityLevel(rawValue: severityString) ?? .medium

        self.howToBreakIt = try container.decodeIfPresent(String.self, forKey: .howToBreakIt) ?? ""
        self.expectedBehavior = try container.decodeIfPresent(String.self, forKey: .expectedBehavior) ?? ""
        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
        self.isSaved = try container.decodeIfPresent(Bool.self, forKey: .isSaved) ?? false
    }

    enum CodingKeys: String, CodingKey {
        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted, isSaved
    }
}




//import Foundation
//
//enum SeverityLevel: String, Codable, CaseIterable, Hashable {
//    case low = "Low"
//    case medium = "Medium"
//    case high = "High"
//    case critical = "Critical"
//
//    var riskWeight: Int {
//        switch self {
//        case .low: return 1
//        case .medium: return 2
//        case .high: return 3
//        case .critical: return 4
//        }
//    }
//}
//
//struct TestHeuristic: Identifiable, Hashable, Codable {
//    let id: String
//    let title: String
//    let platform: String
//    let domain: String
//    let tier: String
//    let technique: String
//    let severity: SeverityLevel
//    let howToBreakIt: String
//    let expectedBehavior: String
//    var isCompleted: Bool
//    var isSaved: Bool
//
//    var code: String { id }
//    var category: String { domain }
//    var subcategory: String { tier }
//    var description: String { technique }
//    var expectedResult: String { expectedBehavior }
//
//    var isMobile: Bool {
//        platform.localizedCaseInsensitiveContains("mobile") ||
//        platform.localizedCaseInsensitiveContains("ios") ||
//        platform.localizedCaseInsensitiveContains("android")
//    }
//
//    var isWeb: Bool {
//        platform.localizedCaseInsensitiveContains("web") ||
//        platform.localizedCaseInsensitiveContains("browser")
//    }
//
//    var isReleaseBlocker: Bool {
//        (severity == .critical || severity == .high) && !isCompleted
//    }
//
//    // Model Logic: Structures raw "How to Break It" instructions into clean numbered steps
//    var breakSteps: [String] {
//        let raw = howToBreakIt.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !raw.isEmpty else { return ["Execute test heuristic against target flow."] }
//
//        // Split on explicit newlines or semicolons first
//        let lineSplit = raw
//            .components(separatedBy: CharacterSet(charactersIn: "\n;"))
//            .map { cleanStepPrefix($0) }
//            .filter { !$0.isEmpty }
//
//        if lineSplit.count > 1 {
//            return lineSplit
//        }
//
//        // Otherwise split multi-sentence instructions cleanly
//        let sentenceSplit = raw
//            .components(separatedBy: ". ")
//            .map { cleanStepPrefix($0) }
//            .filter { !$0.isEmpty }
//
//        if sentenceSplit.count > 1 {
//            return sentenceSplit.map { $0.hasSuffix(".") ? $0 : $0 + "." }
//        }
//
//        return [cleanStepPrefix(raw)]
//    }
//
//    private func cleanStepPrefix(_ text: String) -> String {
//        var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
//        // Strip leading bullets or numbers like "1.", "1)", "-", "•"
//        while let first = s.first, first.isNumber || first == "." || first == ")" || first == "-" || first == "•" || first == " " {
//            if first.isNumber || first == "-" || first == "•" {
//                s.removeFirst()
//                while let next = s.first, next.isNumber || next == "." || next == ")" || next == " " {
//                    s.removeFirst()
//                }
//            } else {
//                break
//            }
//        }
//        return s.trimmingCharacters(in: .whitespacesAndNewlines)
//    }
//
//    func calculateRiskScore() -> Int {
//        let multiplier = (isMobile || isWeb) ? 2 : 1
//        return severity.riskWeight * multiplier
//    }
//
//    func scaleReadinessImpact() -> Int {
//        switch severity {
//        case .critical: return 10
//        case .high: return 6
//        case .medium: return 3
//        case .low: return 1
//        }
//    }
//
//    mutating func toggleCompletion() {
//        isCompleted.toggle()
//    }
//
//    mutating func toggleSaved() {
//        isSaved.toggle()
//    }
//
//    init(
//        id: String = UUID().uuidString,
//        title: String,
//        platform: String = "Mobile",
//        domain: String = "General",
//        tier: String = "Standard",
//        technique: String = "",
//        severity: SeverityLevel = .medium,
//        howToBreakIt: String = "",
//        expectedBehavior: String = "",
//        isCompleted: Bool = false,
//        isSaved: Bool = false
//    ) {
//        self.id = id
//        self.title = title
//        self.platform = platform
//        self.domain = domain
//        self.tier = tier
//        self.technique = technique
//        self.severity = severity
//        self.howToBreakIt = howToBreakIt
//        self.expectedBehavior = expectedBehavior
//        self.isCompleted = isCompleted
//        self.isSaved = isSaved
//    }
//
//    init(from decoder: Decoder) throws {
//        let container = try decoder.container(keyedBy: CodingKeys.self)
//        self.id = try container.decode(String.self, forKey: .id)
//        self.title = try container.decode(String.self, forKey: .title)
//        self.platform = try container.decodeIfPresent(String.self, forKey: .platform) ?? "General"
//        self.domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? "General"
//        self.tier = try container.decodeIfPresent(String.self, forKey: .tier) ?? "Standard"
//        self.technique = try container.decodeIfPresent(String.self, forKey: .technique) ?? ""
//
//        let severityString = try container.decodeIfPresent(String.self, forKey: .severity) ?? "Medium"
//        self.severity = SeverityLevel(rawValue: severityString) ?? .medium
//
//        self.howToBreakIt = try container.decodeIfPresent(String.self, forKey: .howToBreakIt) ?? ""
//        self.expectedBehavior = try container.decodeIfPresent(String.self, forKey: .expectedBehavior) ?? ""
//        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
//        self.isSaved = try container.decodeIfPresent(Bool.self, forKey: .isSaved) ?? false
//    }
//
//    enum CodingKeys: String, CodingKey {
//        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted, isSaved
//    }
//}
//
//
//
//
//
////import Foundation
////
////enum SeverityLevel: String, Codable, CaseIterable, Hashable {
////    case low = "Low"
////    case medium = "Medium"
////    case high = "High"
////    case critical = "Critical"
////
////    var riskWeight: Int {
////        switch self {
////        case .low: return 1
////        case .medium: return 2
////        case .high: return 3
////        case .critical: return 4
////        }
////    }
////}
////
////struct TestHeuristic: Identifiable, Hashable, Codable {
////    let id: String
////    let title: String
////    let platform: String
////    let domain: String
////    let tier: String
////    let technique: String
////    let severity: SeverityLevel
////    let howToBreakIt: String
////    let expectedBehavior: String
////    var isCompleted: Bool
////    var isSaved: Bool
////
////    var code: String { id }
////    var category: String { domain }
////    var subcategory: String { tier }
////    var description: String { technique }
////    var expectedResult: String { expectedBehavior }
////
////    var isMobile: Bool {
////        platform.localizedCaseInsensitiveContains("mobile") ||
////        platform.localizedCaseInsensitiveContains("ios") ||
////        platform.localizedCaseInsensitiveContains("android")
////    }
////
////    var isWeb: Bool {
////        platform.localizedCaseInsensitiveContains("web") ||
////        platform.localizedCaseInsensitiveContains("browser")
////    }
////
////    var isReleaseBlocker: Bool {
////        (severity == .critical || severity == .high) && !isCompleted
////    }
////
////    func calculateRiskScore() -> Int {
////        let multiplier = (isMobile || isWeb) ? 2 : 1
////        return severity.riskWeight * multiplier
////    }
////
////    func scaleReadinessImpact() -> Int {
////        switch severity {
////        case .critical: return 10
////        case .high: return 6
////        case .medium: return 3
////        case .low: return 1
////        }
////    }
////
////    mutating func toggleCompletion() {
////        isCompleted.toggle()
////    }
////
////    mutating func toggleSaved() {
////        isSaved.toggle()
////    }
////
////    init(
////        id: String = UUID().uuidString,
////        title: String,
////        platform: String = "Mobile",
////        domain: String = "General",
////        tier: String = "Standard",
////        technique: String = "",
////        severity: SeverityLevel = .medium,
////        howToBreakIt: String = "",
////        expectedBehavior: String = "",
////        isCompleted: Bool = false,
////        isSaved: Bool = false
////    ) {
////        self.id = id
////        self.title = title
////        self.platform = platform
////        self.domain = domain
////        self.tier = tier
////        self.technique = technique
////        self.severity = severity
////        self.howToBreakIt = howToBreakIt
////        self.expectedBehavior = expectedBehavior
////        self.isCompleted = isCompleted
////        self.isSaved = isSaved
////    }
////
////    init(from decoder: Decoder) throws {
////        let container = try decoder.container(keyedBy: CodingKeys.self)
////        self.id = try container.decode(String.self, forKey: .id)
////        self.title = try container.decode(String.self, forKey: .title)
////        self.platform = try container.decodeIfPresent(String.self, forKey: .platform) ?? "General"
////        self.domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? "General"
////        self.tier = try container.decodeIfPresent(String.self, forKey: .tier) ?? "Standard"
////        self.technique = try container.decodeIfPresent(String.self, forKey: .technique) ?? ""
////
////        let severityString = try container.decodeIfPresent(String.self, forKey: .severity) ?? "Medium"
////        self.severity = SeverityLevel(rawValue: severityString) ?? .medium
////
////        self.howToBreakIt = try container.decodeIfPresent(String.self, forKey: .howToBreakIt) ?? ""
////        self.expectedBehavior = try container.decodeIfPresent(String.self, forKey: .expectedBehavior) ?? ""
////        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
////        self.isSaved = try container.decodeIfPresent(Bool.self, forKey: .isSaved) ?? false
////    }
////
////    enum CodingKeys: String, CodingKey {
////        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted, isSaved
////    }
////}
////
////
////
////
//////import Foundation
//////
//////enum SeverityLevel: String, Codable, CaseIterable, Hashable {
//////    case low = "Low"
//////    case medium = "Medium"
//////    case high = "High"
//////    case critical = "Critical"
//////
//////    var riskWeight: Int {
//////        switch self {
//////        case .low: return 1
//////        case .medium: return 2
//////        case .high: return 3
//////        case .critical: return 4
//////        }
//////    }
//////}
//////
//////struct TestHeuristic: Identifiable, Hashable, Codable {
//////    let id: String
//////    let title: String
//////    let platform: String
//////    let domain: String
//////    let tier: String
//////    let technique: String
//////    let severity: SeverityLevel
//////    let howToBreakIt: String
//////    let expectedBehavior: String
//////    var isCompleted: Bool
//////    var isSaved: Bool
//////
//////    var code: String { id }
//////    var category: String { domain }
//////    var subcategory: String { tier }
//////    var description: String { technique }
//////    var expectedResult: String { expectedBehavior }
//////
//////    var isMobile: Bool {
//////        platform.localizedCaseInsensitiveContains("mobile") ||
//////        platform.localizedCaseInsensitiveContains("ios") ||
//////        platform.localizedCaseInsensitiveContains("android")
//////    }
//////
//////    var isWeb: Bool {
//////        platform.localizedCaseInsensitiveContains("web") ||
//////        platform.localizedCaseInsensitiveContains("browser")
//////    }
//////
//////    var isReleaseBlocker: Bool {
//////        (severity == .critical || severity == .high) && !isCompleted
//////    }
//////
//////    // Model logic: weights severity + multi-surface scale impact for million-user readiness
//////    func calculateRiskScore() -> Int {
//////        let multiplier = (isMobile || isWeb) ? 2 : 1
//////        return severity.riskWeight * multiplier
//////    }
//////
//////    func scaleReadinessImpact() -> Int {
//////        switch severity {
//////        case .critical: return 10
//////        case .high: return 6
//////        case .medium: return 3
//////        case .low: return 1
//////        }
//////    }
//////
//////    mutating func toggleCompletion() {
//////        isCompleted.toggle()
//////    }
//////
//////    mutating func toggleSaved() {
//////        isSaved.toggle()
//////    }
//////
//////    init(
//////        id: String = UUID().uuidString,
//////        title: String,
//////        platform: String = "Mobile",
//////        domain: String = "General",
//////        tier: String = "Standard",
//////        technique: String = "",
//////        severity: SeverityLevel = .medium,
//////        howToBreakIt: String = "",
//////        expectedBehavior: String = "",
//////        isCompleted: Bool = false,
//////        isSaved: Bool = false
//////    ) {
//////        self.id = id
//////        self.title = title
//////        self.platform = platform
//////        self.domain = domain
//////        self.tier = tier
//////        self.technique = technique
//////        self.severity = severity
//////        self.howToBreakIt = howToBreakIt
//////        self.expectedBehavior = expectedBehavior
//////        self.isCompleted = isCompleted
//////        self.isSaved = isSaved
//////    }
//////
//////    init(from decoder: Decoder) throws {
//////        let container = try decoder.container(keyedBy: CodingKeys.self)
//////        self.id = try container.decode(String.self, forKey: .id)
//////        self.title = try container.decode(String.self, forKey: .title)
//////        self.platform = try container.decodeIfPresent(String.self, forKey: .platform) ?? "General"
//////        self.domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? "General"
//////        self.tier = try container.decodeIfPresent(String.self, forKey: .tier) ?? "Standard"
//////        self.technique = try container.decodeIfPresent(String.self, forKey: .technique) ?? ""
//////
//////        let severityString = try container.decodeIfPresent(String.self, forKey: .severity) ?? "Medium"
//////        self.severity = SeverityLevel(rawValue: severityString) ?? .medium
//////
//////        self.howToBreakIt = try container.decodeIfPresent(String.self, forKey: .howToBreakIt) ?? ""
//////        self.expectedBehavior = try container.decodeIfPresent(String.self, forKey: .expectedBehavior) ?? ""
//////        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
//////        self.isSaved = try container.decodeIfPresent(Bool.self, forKey: .isSaved) ?? false
//////    }
//////
//////    enum CodingKeys: String, CodingKey {
//////        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted, isSaved
//////    }
//////}
//////
//////
//////
////////import Foundation
////////
////////enum SeverityLevel: String, Codable, CaseIterable, Hashable {
////////    case low = "Low"
////////    case medium = "Medium"
////////    case high = "High"
////////    case critical = "Critical"
////////
////////    var riskWeight: Int {
////////        switch self {
////////        case .low: return 1
////////        case .medium: return 2
////////        case .high: return 3
////////        case .critical: return 4
////////        }
////////    }
////////}
////////
////////struct TestHeuristic: Identifiable, Hashable, Codable {
////////    let id: String
////////    let title: String
////////    let platform: String
////////    let domain: String
////////    let tier: String
////////    let technique: String
////////    let severity: SeverityLevel
////////    let howToBreakIt: String
////////    let expectedBehavior: String
////////    var isCompleted: Bool
////////
////////    var code: String { id }
////////    var category: String { domain }
////////    var subcategory: String { tier }
////////    var description: String { technique }
////////    var expectedResult: String { expectedBehavior }
////////
////////    var isMobile: Bool {
////////        platform.localizedCaseInsensitiveContains("mobile") ||
////////        platform.localizedCaseInsensitiveContains("ios") ||
////////        platform.localizedCaseInsensitiveContains("android")
////////    }
////////
////////    var isWeb: Bool {
////////        platform.localizedCaseInsensitiveContains("web") ||
////////        platform.localizedCaseInsensitiveContains("browser")
////////    }
////////
////////    var isReleaseBlocker: Bool {
////////        (severity == .critical || severity == .high) && !isCompleted
////////    }
////////
////////    func calculateRiskScore() -> Int {
////////        let multiplier = (isMobile || isWeb) ? 2 : 1
////////        return severity.riskWeight * multiplier
////////    }
////////
////////    mutating func toggleCompletion() {
////////        isCompleted.toggle()
////////    }
////////
////////    init(
////////        id: String = UUID().uuidString,
////////        title: String,
////////        platform: String = "Mobile",
////////        domain: String = "General",
////////        tier: String = "Standard",
////////        technique: String = "",
////////        severity: SeverityLevel = .medium,
////////        howToBreakIt: String = "",
////////        expectedBehavior: String = "",
////////        isCompleted: Bool = false
////////    ) {
////////        self.id = id
////////        self.title = title
////////        self.platform = platform
////////        self.domain = domain
////////        self.tier = tier
////////        self.technique = technique
////////        self.severity = severity
////////        self.howToBreakIt = howToBreakIt
////////        self.expectedBehavior = expectedBehavior
////////        self.isCompleted = isCompleted
////////    }
////////
////////    init(from decoder: Decoder) throws {
////////        let container = try decoder.container(keyedBy: CodingKeys.self)
////////        self.id = try container.decode(String.self, forKey: .id)
////////        self.title = try container.decode(String.self, forKey: .title)
////////        self.platform = try container.decodeIfPresent(String.self, forKey: .platform) ?? "General"
////////        self.domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? "General"
////////        self.tier = try container.decodeIfPresent(String.self, forKey: .tier) ?? "Standard"
////////        self.technique = try container.decodeIfPresent(String.self, forKey: .technique) ?? ""
////////
////////        let severityString = try container.decodeIfPresent(String.self, forKey: .severity) ?? "Medium"
////////        self.severity = SeverityLevel(rawValue: severityString) ?? .medium
////////
////////        self.howToBreakIt = try container.decodeIfPresent(String.self, forKey: .howToBreakIt) ?? ""
////////        self.expectedBehavior = try container.decodeIfPresent(String.self, forKey: .expectedBehavior) ?? ""
////////        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
////////    }
////////
////////    enum CodingKeys: String, CodingKey {
////////        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted
////////    }
////////}
//////
//////
//////
//////
////////import Foundation
////////
////////enum SeverityLevel: String, Codable, CaseIterable, Hashable {
////////    case low = "Low"
////////    case medium = "Medium"
////////    case high = "High"
////////    case critical = "Critical"
////////}
////////
////////struct TestHeuristic: Identifiable, Hashable, Codable {
////////    let id: String
////////    let title: String
////////    let platform: String
////////    let domain: String
////////    let tier: String
////////    let technique: String
////////    let severity: SeverityLevel
////////    let howToBreakIt: String
////////    let expectedBehavior: String
////////    var isCompleted: Bool
////////    
////////    // Computed helper properties to keep your existing views working with zero extra UI changes
////////    var code: String { id }
////////    var category: String { domain }
////////    var subcategory: String { tier }
////////    var description: String { technique }
////////    var expectedResult: String { expectedBehavior }
////////    
////////    init(from decoder: Decoder) throws {
////////        let container = try decoder.container(keyedBy: CodingKeys.self)
////////        self.id = try container.decode(String.self, forKey: .id)
////////        self.title = try container.decode(String.self, forKey: .title)
////////        self.platform = try container.decodeIfPresent(String.self, forKey: .platform) ?? "General"
////////        self.domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? "General"
////////        self.tier = try container.decodeIfPresent(String.self, forKey: .tier) ?? "Standard"
////////        self.technique = try container.decodeIfPresent(String.self, forKey: .technique) ?? ""
////////        
////////        let severityString = try container.decodeIfPresent(String.self, forKey: .severity) ?? "Medium"
////////        self.severity = SeverityLevel(rawValue: severityString) ?? .medium
////////        
////////        self.howToBreakIt = try container.decodeIfPresent(String.self, forKey: .howToBreakIt) ?? ""
////////        self.expectedBehavior = try container.decodeIfPresent(String.self, forKey: .expectedBehavior) ?? ""
////////        self.isCompleted = try container.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
////////    }
////////    
////////    enum CodingKeys: String, CodingKey {
////////        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted
////////    }
////////}
