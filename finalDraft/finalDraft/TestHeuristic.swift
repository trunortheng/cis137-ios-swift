import Foundation

enum SeverityLevel: String, Codable, CaseIterable, Hashable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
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
    
    // Computed helper properties to keep your existing views working with zero extra UI changes
    var code: String { id }
    var category: String { domain }
    var subcategory: String { tier }
    var description: String { technique }
    var expectedResult: String { expectedBehavior }
    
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
    }
    
    enum CodingKeys: String, CodingKey {
        case id, title, platform, domain, tier, technique, severity, howToBreakIt, expectedBehavior, isCompleted
    }
}
