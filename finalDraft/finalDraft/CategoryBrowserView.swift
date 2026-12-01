import SwiftUI

struct CategoryBrowserView: View {
    let category: String?
    @ObservedObject var viewModel: BreakItViewModel
    @State private var localSearch: String = ""
    
    private var isMasterList: Bool {
        category == nil || category == "ALL_CASES"
    }
    
    var body: some View {
        let items = viewModel.filteredCases(for: category, localSearch: localSearch)
        let grouped = Dictionary(grouping: items) { item in
            isMasterList ? item.domain : item.tier
        }
        let sortedKeys = grouped.keys.sorted()
        
        VStack(spacing: 0) {
            if items.isEmpty {
                ContentUnavailableView.search(text: localSearch)
                    .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
                        ForEach(sortedKeys, id: \.self) { sectionKey in
                            let sectionItems = grouped[sectionKey] ?? []
                            let compositeKey = "\(category ?? "ALL")_\(sectionKey)"
                            let isCollapsed = viewModel.collapsedSections.contains(compositeKey)
                            
                            Section {
                                if !isCollapsed {
                                    ForEach(sectionItems) { heuristic in
                                        NavigationLink(destination: TestHeuristicDetailView(heuristic: heuristic)) {
                                            TestHeuristicRowView(item: heuristic, showCategoryBadge: isMasterList)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            } header: {
                                sectionHeader(
                                    title: sectionKey,
                                    count: sectionItems.count,
                                    isCollapsed: isCollapsed
                                ) {
                                    withAnimation(.snappy(duration: 0.2)) {
                                        viewModel.toggleSection(compositeKey)
                                    }
                                }
                            }
                            .id(sectionKey)
                        }
                    }
                    .padding()
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(isMasterList ? "All Test Cases" : (category ?? ""))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $localSearch, prompt: "Filter heuristics...")
    }
    
    private func sectionHeader(
        title: String,
        count: Int,
        isCollapsed: Bool,
        onToggle: @escaping () -> Void
    ) -> some View {
        Button(action: onToggle) {
            HStack(spacing: 8) {
                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                    .frame(width: 14)
                
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Text("\(count)")
                    .font(.caption2.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}
