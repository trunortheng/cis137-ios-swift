import SwiftUI

struct CategoryHubView: View {
    @ObservedObject var viewModel: BreakItViewModel
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Show search results banner/list if user is searching
                    if !viewModel.globalSearchResults.isEmpty {
                        searchPreviewSection
                    }
                    
                    NavigationLink(destination: CategoryBrowserView(category: "ALL_CASES", viewModel: viewModel)) {
                        HStack {
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("All Test Cases")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text("Browse all \(viewModel.allTestCases.count) heuristics across categories")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding()
                        .background(Color.accentColor)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(viewModel.categorySummaries, id: \.category) { summary in
                            NavigationLink(destination: CategoryBrowserView(category: summary.category, viewModel: viewModel)) {
                                CategoryCardView(
                                    category: summary.category,
                                    count: summary.count,
                                    icon: summary.icon,
                                    color: summary.color
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("BreakIt Hub")
            .searchable(text: $viewModel.searchQuery, prompt: "Search all heuristics...")
            .navigationDestination(for: TestHeuristic.self) { heuristic in
                TestHeuristicDetailView(heuristic: heuristic)
            }
        }
    }
    
    private var searchPreviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Search Results (\(viewModel.globalSearchResults.count))")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.globalSearchResults) { heuristic in
                        NavigationLink(destination: TestHeuristicDetailView(heuristic: heuristic)) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(heuristic.id)
                                    .font(.caption2.monospaced().bold())
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor.opacity(0.2))
                                    .cornerRadius(4)
                                Text(heuristic.title)
                                    .font(.subheadline.bold())
                                    .lineLimit(1)
                                    .foregroundColor(.primary)
                                Text(heuristic.domain)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .frame(width: 220, height: 95)
                            .background(Color(.secondarySystemGroupedBackground))
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}
