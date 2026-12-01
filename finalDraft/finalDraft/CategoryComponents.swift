import SwiftUI

struct CategoryCardView: View {
    let category: String
    let count: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                Spacer()
                
                Text("\(count)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            
            Text(category)
                .font(.subheadline.bold())
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct TestHeuristicRowView: View {
    let item: TestHeuristic
    var showCategoryBadge: Bool = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(item.code)
                        .font(.caption.monospaced().weight(.semibold))
                        .foregroundStyle(.secondary)
                    
                    if showCategoryBadge {
                        Text(item.category)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Color.accentColor.opacity(0.12))
                            .foregroundStyle(Color.accentColor)
                            .clipShape(Capsule())
                    }
                }
                
                Text(item.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer(minLength: 8)
            
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct TestHeuristicDetailView: View {
    let heuristic: TestHeuristic
    
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(heuristic.code)
                            .font(.caption.monospaced().bold())
                            .foregroundStyle(Color.accentColor)
                        Text("•")
                            .foregroundStyle(.secondary)
                        Text(heuristic.category)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    
                    Text(heuristic.title)
                        .font(.headline)
                }
                .padding(.vertical, 4)
            }
            
            Section("Subcategory") {
                Text(heuristic.subcategory)
                    .font(.subheadline)
            }
            
            Section("Severity") {
                Text(heuristic.severity.rawValue)
                    .font(.subheadline)
            }
            
            Section("Description") {
                Text(heuristic.description)
                    .font(.subheadline)
            }
            
            Section("How to Break It") {
                Text(heuristic.howToBreakIt)
                    .font(.subheadline)
            }
            
            Section("Expected Result") {
                Text(heuristic.expectedResult)
                    .font(.subheadline)
            }
        }
        .navigationTitle(heuristic.code)
        .navigationBarTitleDisplayMode(.inline)
    }
}
