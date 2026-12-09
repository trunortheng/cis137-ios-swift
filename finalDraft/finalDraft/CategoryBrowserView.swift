import SwiftUI

struct CategoryBrowserView: View {
    let platformTitle: String
    @ObservedObject var viewModel: BreakItViewModel
    @State private var localSearch: String = ""
    @State private var selectedDomain: String? = nil
    @State private var showCategorySheet: Bool = false
    @State private var showClearPlanConfirm: Bool = false

    var body: some View {
        let allPlatformItems = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
        let groupedAll = Dictionary(grouping: allPlatformItems) { $0.domain }
        let sortedDomains = groupedAll.keys.sorted()

        let visibleItems: [TestHeuristic] = {
            guard let chosen = selectedDomain, sortedDomains.contains(chosen) else {
                return allPlatformItems
            }
            return groupedAll[chosen] ?? []
        }()

        let visibleGrouped = Dictionary(grouping: visibleItems) { $0.domain }
        let visibleDomains = visibleGrouped.keys.sorted()

        VStack(spacing: 0) {
            if allPlatformItems.isEmpty {
                ContentUnavailableView(
                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
                    description: Text(
                        platformTitle == "Saved"
                        ? "Tap 'Save' on any test case or bookmark a category from Mobile or Web."
                        : "Try adjusting your search filter."
                    )
                )
            } else {
                if sortedDomains.count > 1 {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(selectedDomain == nil ? "All Categories (\(sortedDomains.count))" : "Category: \(selectedDomain!)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)

                            Spacer()

                            Button {
                                showCategorySheet = true
                            } label: {
                                Label("Browse All", systemImage: "square.grid.2x2")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(Color.accentColor)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                categoryChip(
                                    title: "All",
                                    count: allPlatformItems.count,
                                    isSelected: selectedDomain == nil
                                ) {
                                    withAnimation(.snappy(duration: 0.2)) {
                                        selectedDomain = nil
                                    }
                                }

                                ForEach(sortedDomains, id: \.self) { domain in
                                    let count = groupedAll[domain]?.count ?? 0
                                    categoryChip(
                                        title: domain,
                                        count: count,
                                        isSelected: selectedDomain == domain
                                    ) {
                                        withAnimation(.snappy(duration: 0.2)) {
                                            selectedDomain = (selectedDomain == domain) ? nil : domain
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 10)
                    .background(Color(.systemGroupedBackground))
                }

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(visibleDomains, id: \.self) { domainKey in
                            let domainItems = visibleGrouped[domainKey] ?? []
                            let sectionKey = "\(platformTitle)_\(domainKey)"
                            let isCollapsed = selectedDomain == nil && viewModel.collapsedSections.contains(sectionKey)
                            let allInDomainSaved = viewModel.isAllSavedForDomain(
                                domainKey,
                                platform: platformTitle == "Saved" ? nil : platformTitle
                            )

                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 8) {
                                    Button {
                                        if selectedDomain != nil {
                                            withAnimation(.snappy(duration: 0.2)) {
                                                selectedDomain = nil
                                            }
                                        } else {
                                            withAnimation(.snappy(duration: 0.2)) {
                                                viewModel.toggleSection(sectionKey)
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: selectedDomain != nil ? "line.3.horizontal.decrease.circle.fill" : (isCollapsed ? "chevron.right" : "chevron.down"))
                                                .font(.caption.bold())
                                                .foregroundStyle(selectedDomain != nil ? Color.accentColor : .secondary)

                                            Text(domainKey)
                                                .font(.subheadline.bold())
                                                .foregroundStyle(.primary)
                                                .lineLimit(1)

                                            Spacer()

                                            Text("\(domainItems.count)")
                                                .font(.caption2.monospacedDigit().weight(.semibold))
                                                .foregroundStyle(.secondary)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background(Color(.tertiarySystemFill))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        withAnimation(.snappy(duration: 0.2)) {
                                            if platformTitle == "Saved" {
                                                viewModel.setSavedForDomain(domainKey, platform: nil, saved: false)
                                            } else {
                                                viewModel.setSavedForDomain(domainKey, platform: platformTitle, saved: !allInDomainSaved)
                                            }
                                        }
                                    } label: {
                                        if platformTitle == "Saved" {
                                            Image(systemName: "trash")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(.red)
                                                .padding(6)
                                                .background(Color.red.opacity(0.14))
                                                .clipShape(Circle())
                                        } else {
                                            Image(systemName: allInDomainSaved ? "bookmark.fill" : "bookmark")
                                                .font(.caption.weight(.semibold))
                                                .foregroundStyle(allInDomainSaved ? Color.accentColor : .secondary)
                                                .padding(6)
                                                .background(allInDomainSaved ? Color.accentColor.opacity(0.16) : Color(.tertiarySystemFill))
                                                .clipShape(Circle())
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                                if !isCollapsed {
                                    ForEach(domainItems) { item in
                                        NavigationLink(
                                            destination: TestHeuristicDetailView(
                                                heuristic: item,
                                                viewModel: viewModel,
                                                siblings: visibleItems
                                            )
                                        ) {
                                            TestHeuristicRowView(
                                                item: item,
                                                showPlatformBadge: platformTitle == "Saved"
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 4)
                    .padding(.bottom, 88)
                }
                .id(selectedDomain ?? "ALL_\(platformTitle)")
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if platformTitle == "Saved" {
                        Button(role: .destructive) {
                            showClearPlanConfirm = true
                        } label: {
                            Label("Remove All from Test Plan", systemImage: "trash")
                        }
                        .disabled(viewModel.savedCases.isEmpty)
                    } else {
                        Button {
                            withAnimation(.snappy(duration: 0.2)) {
                                viewModel.setSavedForPlatform(platformTitle, saved: true)
                            }
                        } label: {
                            Label("Bookmark All \(platformTitle) Cases", systemImage: "bookmark.fill")
                        }
                        .disabled(viewModel.isAllSavedForPlatform(platformTitle))

                        Button(role: .destructive) {
                            withAnimation(.snappy(duration: 0.2)) {
                                viewModel.setSavedForPlatform(platformTitle, saved: false)
                            }
                        } label: {
                            Label("Remove All \(platformTitle) Bookmarks", systemImage: "bookmark")
                        }
                        .disabled(allPlatformItems.allSatisfy { !$0.isSaved })

                        if let activeCategory = selectedDomain {
                            Divider()
                            let catSaved = viewModel.isAllSavedForDomain(activeCategory, platform: platformTitle)
                            Button {
                                withAnimation(.snappy(duration: 0.2)) {
                                    viewModel.setSavedForDomain(activeCategory, platform: platformTitle, saved: !catSaved)
                                }
                            } label: {
                                Label(
                                    catSaved ? "Remove \"\(activeCategory)\" Bookmark" : "Bookmark \"\(activeCategory)\"",
                                    systemImage: catSaved ? "bookmark.fill" : "bookmark"
                                )
                            }
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.body.weight(.semibold))
                }
            }
        }
        .confirmationDialog(
            "Remove all test cases from your Release Run?",
            isPresented: $showClearPlanConfirm,
            titleVisibility: .visible
        ) {
            Button("Remove All (\(viewModel.savedCases.count))", role: .destructive) {
                withAnimation(.snappy(duration: 0.2)) {
                    viewModel.setSavedForPlatform("Saved", saved: false)
                    selectedDomain = nil
                }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showCategorySheet) {
            NavigationStack {
                List {
                    Button {
                        selectedDomain = nil
                        showCategorySheet = false
                    } label: {
                        HStack {
                            Text("All Categories")
                                .font(.subheadline.weight(.semibold))
                            Spacer()
                            Text("\(allPlatformItems.count)")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                            if selectedDomain == nil {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                    }
                    .foregroundStyle(.primary)

                    ForEach(sortedDomains, id: \.self) { domain in
                        let domainList = groupedAll[domain] ?? []
                        let passedCount = domainList.filter { $0.isCompleted }.count
                        let isDomainSaved = viewModel.isAllSavedForDomain(
                            domain,
                            platform: platformTitle == "Saved" ? nil : platformTitle
                        )

                        HStack(spacing: 12) {
                            Button {
                                selectedDomain = domain
                                showCategorySheet = false
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(domain)
                                            .font(.subheadline.weight(.medium))
                                        Text("\(passedCount)/\(domainList.count) passed")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(domainList.count)")
                                        .font(.caption.monospacedDigit().weight(.semibold))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(Color(.tertiarySystemFill))
                                        .clipShape(Capsule())
                                }
                            }
                            .buttonStyle(.plain)

                            Button {
                                if platformTitle == "Saved" {
                                    viewModel.setSavedForDomain(domain, platform: nil, saved: false)
                                } else {
                                    viewModel.setSavedForDomain(domain, platform: platformTitle, saved: !isDomainSaved)
                                }
                            } label: {
                                Image(systemName: platformTitle == "Saved" ? "trash" : (isDomainSaved ? "bookmark.fill" : "bookmark"))
                                    .foregroundStyle(platformTitle == "Saved" ? .red : (isDomainSaved ? Color.accentColor : .secondary))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .navigationTitle("\(platformTitle) Categories")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Done") {
                            showCategorySheet = false
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
    }

    private func categoryChip(
        title: String,
        count: Int,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                Text("\(count)")
                    .font(.caption2.monospacedDigit())
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.10))
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}




//import SwiftUI
//
//struct CategoryBrowserView: View {
//    let platformTitle: String
//    @ObservedObject var viewModel: BreakItViewModel
//    @State private var localSearch: String = ""
//    @State private var selectedDomain: String? = nil
//    @State private var showCategorySheet: Bool = false
//    @State private var showClearPlanConfirm: Bool = false
//
//    var body: some View {
//        let allPlatformItems = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
//        let groupedAll = Dictionary(grouping: allPlatformItems) { $0.domain }
//        let sortedDomains = groupedAll.keys.sorted()
//
//        let visibleItems: [TestHeuristic] = {
//            guard let chosen = selectedDomain, sortedDomains.contains(chosen) else {
//                return allPlatformItems
//            }
//            return groupedAll[chosen] ?? []
//        }()
//
//        let visibleGrouped = Dictionary(grouping: visibleItems) { $0.domain }
//        let visibleDomains = visibleGrouped.keys.sorted()
//
//        VStack(spacing: 0) {
//            if allPlatformItems.isEmpty {
//                ContentUnavailableView(
//                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
//                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
//                    description: Text(
//                        platformTitle == "Saved"
//                        ? "Tap 'Save' on any test case or bookmark a category from Mobile or Web."
//                        : "Try adjusting your search filter."
//                    )
//                )
//            } else {
//                if sortedDomains.count > 1 {
//                    VStack(alignment: .leading, spacing: 8) {
//                        HStack {
//                            Text(selectedDomain == nil ? "All Categories (\(sortedDomains.count))" : "Category: \(selectedDomain!)")
//                                .font(.caption.weight(.semibold))
//                                .foregroundStyle(.secondary)
//                                .lineLimit(1)
//
//                            Spacer()
//
//                            Button {
//                                showCategorySheet = true
//                            } label: {
//                                Label("Browse All", systemImage: "square.grid.2x2")
//                                    .font(.caption.weight(.semibold))
//                                    .foregroundStyle(Color.accentColor)
//                            }
//                            .buttonStyle(.plain)
//                        }
//                        .padding(.horizontal)
//
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 8) {
//                                categoryChip(
//                                    title: "All",
//                                    count: allPlatformItems.count,
//                                    isSelected: selectedDomain == nil
//                                ) {
//                                    withAnimation(.snappy(duration: 0.2)) {
//                                        selectedDomain = nil
//                                    }
//                                }
//
//                                ForEach(sortedDomains, id: \.self) { domain in
//                                    let count = groupedAll[domain]?.count ?? 0
//                                    categoryChip(
//                                        title: domain,
//                                        count: count,
//                                        isSelected: selectedDomain == domain
//                                    ) {
//                                        withAnimation(.snappy(duration: 0.2)) {
//                                            selectedDomain = (selectedDomain == domain) ? nil : domain
//                                        }
//                                    }
//                                }
//                            }
//                            .padding(.horizontal)
//                        }
//                    }
//                    .padding(.vertical, 10)
//                    .background(Color(.systemGroupedBackground))
//                }
//
//                ScrollView {
//                    LazyVStack(alignment: .leading, spacing: 12) {
//                        ForEach(visibleDomains, id: \.self) { domainKey in
//                            let domainItems = visibleGrouped[domainKey] ?? []
//                            let sectionKey = "\(platformTitle)_\(domainKey)"
//                            let isCollapsed = selectedDomain == nil && viewModel.collapsedSections.contains(sectionKey)
//                            let allInDomainSaved = viewModel.isAllSavedForDomain(
//                                domainKey,
//                                platform: platformTitle == "Saved" ? nil : platformTitle
//                            )
//
//                            VStack(alignment: .leading, spacing: 10) {
//                                HStack(spacing: 8) {
//                                    Button {
//                                        if selectedDomain != nil {
//                                            withAnimation(.snappy(duration: 0.2)) {
//                                                selectedDomain = nil
//                                            }
//                                        } else {
//                                            withAnimation(.snappy(duration: 0.2)) {
//                                                viewModel.toggleSection(sectionKey)
//                                            }
//                                        }
//                                    } label: {
//                                        HStack(spacing: 8) {
//                                            Image(systemName: selectedDomain != nil ? "line.3.horizontal.decrease.circle.fill" : (isCollapsed ? "chevron.right" : "chevron.down"))
//                                                .font(.caption.bold())
//                                                .foregroundStyle(selectedDomain != nil ? Color.accentColor : .secondary)
//
//                                            Text(domainKey)
//                                                .font(.subheadline.bold())
//                                                .foregroundStyle(.primary)
//                                                .lineLimit(1)
//
//                                            Spacer()
//
//                                            Text("\(domainItems.count)")
//                                                .font(.caption2.monospacedDigit().weight(.semibold))
//                                                .foregroundStyle(.secondary)
//                                                .padding(.horizontal, 8)
//                                                .padding(.vertical, 3)
//                                                .background(Color(.tertiarySystemFill))
//                                                .clipShape(Capsule())
//                                        }
//                                    }
//                                    .buttonStyle(.plain)
//
//                                    // Consistent bookmark icon for bulk category save/unsave
//                                    Button {
//                                        withAnimation(.snappy(duration: 0.2)) {
//                                            if platformTitle == "Saved" {
//                                                viewModel.setSavedForDomain(domainKey, platform: nil, saved: false)
//                                            } else {
//                                                viewModel.setSavedForDomain(domainKey, platform: platformTitle, saved: !allInDomainSaved)
//                                            }
//                                        }
//                                    } label: {
//                                        if platformTitle == "Saved" {
//                                            Image(systemName: "trash")
//                                                .font(.caption.weight(.semibold))
//                                                .foregroundStyle(.red)
//                                                .padding(6)
//                                                .background(Color.red.opacity(0.14))
//                                                .clipShape(Circle())
//                                        } else {
//                                            Image(systemName: allInDomainSaved ? "bookmark.fill" : "bookmark")
//                                                .font(.caption.weight(.semibold))
//                                                .foregroundStyle(allInDomainSaved ? Color.accentColor : .secondary)
//                                                .padding(6)
//                                                .background(allInDomainSaved ? Color.accentColor.opacity(0.16) : Color(.tertiarySystemFill))
//                                                .clipShape(Circle())
//                                        }
//                                    }
//                                    .buttonStyle(.plain)
//                                }
//                                .padding(.horizontal, 12)
//                                .padding(.vertical, 10)
//                                .background(Color(.secondarySystemGroupedBackground))
//                                .clipShape(RoundedRectangle(cornerRadius: 10))
//
//                                if !isCollapsed {
//                                    ForEach(domainItems) { item in
//                                        NavigationLink(
//                                            destination: TestHeuristicDetailView(
//                                                heuristic: item,
//                                                viewModel: viewModel,
//                                                siblings: visibleItems
//                                            )
//                                        ) {
//                                            TestHeuristicRowView(
//                                                item: item,
//                                                showPlatformBadge: platformTitle == "Saved"
//                                            )
//                                        }
//                                        .buttonStyle(.plain)
//                                    }
//                                }
//                            }
//                        }
//                    }
//                    .padding(.horizontal)
//                    .padding(.top, 4)
//                    .padding(.bottom, 88)
//                }
//                .id(selectedDomain ?? "ALL_\(platformTitle)")
//            }
//        }
//        .background(Color(.systemGroupedBackground))
//        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
//        .navigationBarTitleDisplayMode(.inline)
//        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
//        .toolbar {
//            ToolbarItem(placement: .topBarTrailing) {
//                Menu {
//                    if platformTitle == "Saved" {
//                        Button(role: .destructive) {
//                            showClearPlanConfirm = true
//                        } label: {
//                            Label("Remove All from Test Plan", systemImage: "trash")
//                        }
//                        .disabled(viewModel.savedCases.isEmpty)
//                    } else {
//                        Button {
//                            withAnimation(.snappy(duration: 0.2)) {
//                                viewModel.setSavedForPlatform(platformTitle, saved: true)
//                            }
//                        } label: {
//                            Label("Bookmark All \(platformTitle) Cases", systemImage: "bookmark.fill")
//                        }
//                        .disabled(viewModel.isAllSavedForPlatform(platformTitle))
//
//                        Button(role: .destructive) {
//                            withAnimation(.snappy(duration: 0.2)) {
//                                viewModel.setSavedForPlatform(platformTitle, saved: false)
//                            }
//                        } label: {
//                            Label("Remove All \(platformTitle) Bookmarks", systemImage: "bookmark")
//                        }
//                        .disabled(allPlatformItems.allSatisfy { !$0.isSaved })
//
//                        if let activeCategory = selectedDomain {
//                            Divider()
//                            let catSaved = viewModel.isAllSavedForDomain(activeCategory, platform: platformTitle)
//                            Button {
//                                withAnimation(.snappy(duration: 0.2)) {
//                                    viewModel.setSavedForDomain(activeCategory, platform: platformTitle, saved: !catSaved)
//                                }
//                            } label: {
//                                Label(
//                                    catSaved ? "Remove \"\(activeCategory)\" Bookmark" : "Bookmark \"\(activeCategory)\"",
//                                    systemImage: catSaved ? "bookmark.fill" : "bookmark"
//                                )
//                            }
//                        }
//                    }
//                } label: {
//                    Image(systemName: "ellipsis.circle")
//                        .font(.body.weight(.semibold))
//                }
//            }
//        }
//        .confirmationDialog(
//            "Remove all test cases from your Release Run?",
//            isPresented: $showClearPlanConfirm,
//            titleVisibility: .visible
//        ) {
//            Button("Remove All (\(viewModel.savedCases.count))", role: .destructive) {
//                withAnimation(.snappy(duration: 0.2)) {
//                    viewModel.setSavedForPlatform("Saved", saved: false)
//                    selectedDomain = nil
//                }
//            }
//            Button("Cancel", role: .cancel) {}
//        }
//        .sheet(isPresented: $showCategorySheet) {
//            NavigationStack {
//                List {
//                    Button {
//                        selectedDomain = nil
//                        showCategorySheet = false
//                    } label: {
//                        HStack {
//                            Text("All Categories")
//                                .font(.subheadline.weight(.semibold))
//                            Spacer()
//                            Text("\(allPlatformItems.count)")
//                                .font(.caption.monospacedDigit())
//                                .foregroundStyle(.secondary)
//                            if selectedDomain == nil {
//                                Image(systemName: "checkmark")
//                                    .foregroundStyle(Color.accentColor)
//                            }
//                        }
//                    }
//                    .foregroundStyle(.primary)
//
//                    ForEach(sortedDomains, id: \.self) { domain in
//                        let domainList = groupedAll[domain] ?? []
//                        let passedCount = domainList.filter { $0.isCompleted }.count
//                        let isDomainSaved = viewModel.isAllSavedForDomain(
//                            domain,
//                            platform: platformTitle == "Saved" ? nil : platformTitle
//                        )
//
//                        HStack(spacing: 12) {
//                            Button {
//                                selectedDomain = domain
//                                showCategorySheet = false
//                            } label: {
//                                HStack {
//                                    VStack(alignment: .leading, spacing: 2) {
//                                        Text(domain)
//                                            .font(.subheadline.weight(.medium))
//                                        Text("\(passedCount)/\(domainList.count) passed")
//                                            .font(.caption2)
//                                            .foregroundStyle(.secondary)
//                                    }
//                                    Spacer()
//                                    Text("\(domainList.count)")
//                                        .font(.caption.monospacedDigit().weight(.semibold))
//                                        .padding(.horizontal, 8)
//                                        .padding(.vertical, 3)
//                                        .background(Color(.tertiarySystemFill))
//                                        .clipShape(Capsule())
//                                }
//                            }
//                            .buttonStyle(.plain)
//
//                            Button {
//                                if platformTitle == "Saved" {
//                                    viewModel.setSavedForDomain(domain, platform: nil, saved: false)
//                                } else {
//                                    viewModel.setSavedForDomain(domain, platform: platformTitle, saved: !isDomainSaved)
//                                }
//                            } label: {
//                                Image(systemName: platformTitle == "Saved" ? "trash" : (isDomainSaved ? "bookmark.fill" : "bookmark"))
//                                    .foregroundStyle(platformTitle == "Saved" ? .red : (isDomainSaved ? Color.accentColor : .secondary))
//                            }
//                            .buttonStyle(.plain)
//                        }
//                    }
//                }
//                .navigationTitle("\(platformTitle) Categories")
//                .navigationBarTitleDisplayMode(.inline)
//                .toolbar {
//                    ToolbarItem(placement: .topBarTrailing) {
//                        Button("Done") {
//                            showCategorySheet = false
//                        }
//                    }
//                }
//            }
//            .presentationDetents([.medium, .large])
//        }
//    }
//
//    private func categoryChip(
//        title: String,
//        count: Int,
//        isSelected: Bool,
//        action: @escaping () -> Void
//    ) -> some View {
//        Button(action: action) {
//            HStack(spacing: 6) {
//                Text(title)
//                    .font(.caption.weight(.semibold))
//                    .lineLimit(1)
//                Text("\(count)")
//                    .font(.caption2.monospacedDigit())
//                    .padding(.horizontal, 6)
//                    .padding(.vertical, 2)
//                    .background(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.10))
//                    .clipShape(Capsule())
//            }
//            .padding(.horizontal, 12)
//            .padding(.vertical, 8)
//            .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
//            .foregroundStyle(isSelected ? .white : .primary)
//            .clipShape(Capsule())
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//
//
//
//
//
////import SwiftUI
////
////struct CategoryBrowserView: View {
////    let platformTitle: String
////    @ObservedObject var viewModel: BreakItViewModel
////    @State private var localSearch: String = ""
////    @State private var selectedDomain: String? = nil
////    @State private var showCategorySheet: Bool = false
////    @State private var showClearPlanConfirm: Bool = false
////
////    var body: some View {
////        let allPlatformItems = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
////        let groupedAll = Dictionary(grouping: allPlatformItems) { $0.domain }
////        let sortedDomains = groupedAll.keys.sorted()
////
////        let visibleItems: [TestHeuristic] = {
////            guard let chosen = selectedDomain, sortedDomains.contains(chosen) else {
////                return allPlatformItems
////            }
////            return groupedAll[chosen] ?? []
////        }()
////
////        let visibleGrouped = Dictionary(grouping: visibleItems) { $0.domain }
////        let visibleDomains = visibleGrouped.keys.sorted()
////
////        VStack(spacing: 0) {
////            if allPlatformItems.isEmpty {
////                ContentUnavailableView(
////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
////                    description: Text(
////                        platformTitle == "Saved"
////                        ? "Tap 'Save' on any test case or add an entire Mobile/Web category."
////                        : "Try adjusting your search filter."
////                    )
////                )
////            } else {
////                if sortedDomains.count > 1 {
////                    VStack(alignment: .leading, spacing: 8) {
////                        HStack {
////                            Text(selectedDomain == nil ? "All Categories (\(sortedDomains.count))" : "Category: \(selectedDomain!)")
////                                .font(.caption.weight(.semibold))
////                                .foregroundStyle(.secondary)
////                                .lineLimit(1)
////
////                            Spacer()
////
////                            Button {
////                                showCategorySheet = true
////                            } label: {
////                                Label("Browse All", systemImage: "square.grid.2x2")
////                                    .font(.caption.weight(.semibold))
////                                    .foregroundStyle(Color.accentColor)
////                            }
////                            .buttonStyle(.plain)
////                        }
////                        .padding(.horizontal)
////
////                        ScrollView(.horizontal, showsIndicators: false) {
////                            HStack(spacing: 8) {
////                                categoryChip(
////                                    title: "All",
////                                    count: allPlatformItems.count,
////                                    isSelected: selectedDomain == nil
////                                ) {
////                                    withAnimation(.snappy(duration: 0.2)) {
////                                        selectedDomain = nil
////                                    }
////                                }
////
////                                ForEach(sortedDomains, id: \.self) { domain in
////                                    let count = groupedAll[domain]?.count ?? 0
////                                    categoryChip(
////                                        title: domain,
////                                        count: count,
////                                        isSelected: selectedDomain == domain
////                                    ) {
////                                        withAnimation(.snappy(duration: 0.2)) {
////                                            selectedDomain = (selectedDomain == domain) ? nil : domain
////                                        }
////                                    }
////                                }
////                            }
////                            .padding(.horizontal)
////                        }
////                    }
////                    .padding(.vertical, 10)
////                    .background(Color(.systemGroupedBackground))
////                }
////
////                ScrollView {
////                    LazyVStack(alignment: .leading, spacing: 12) {
////                        ForEach(visibleDomains, id: \.self) { domainKey in
////                            let domainItems = visibleGrouped[domainKey] ?? []
////                            let sectionKey = "\(platformTitle)_\(domainKey)"
////                            let isCollapsed = selectedDomain == nil && viewModel.collapsedSections.contains(sectionKey)
////                            let allInDomainSaved = viewModel.isAllSavedForDomain(
////                                domainKey,
////                                platform: platformTitle == "Saved" ? nil : platformTitle
////                            )
////
////                            VStack(alignment: .leading, spacing: 10) {
////                                HStack(spacing: 8) {
////                                    Button {
////                                        if selectedDomain != nil {
////                                            withAnimation(.snappy(duration: 0.2)) {
////                                                selectedDomain = nil
////                                            }
////                                        } else {
////                                            withAnimation(.snappy(duration: 0.2)) {
////                                                viewModel.toggleSection(sectionKey)
////                                            }
////                                        }
////                                    } label: {
////                                        HStack(spacing: 8) {
////                                            Image(systemName: selectedDomain != nil ? "line.3.horizontal.decrease.circle.fill" : (isCollapsed ? "chevron.right" : "chevron.down"))
////                                                .font(.caption.bold())
////                                                .foregroundStyle(selectedDomain != nil ? Color.accentColor : .secondary)
////
////                                            Text(domainKey)
////                                                .font(.subheadline.bold())
////                                                .foregroundStyle(.primary)
////                                                .lineLimit(1)
////
////                                            Spacer()
////
////                                            Text("\(domainItems.count)")
////                                                .font(.caption2.monospacedDigit().weight(.semibold))
////                                                .foregroundStyle(.secondary)
////                                                .padding(.horizontal, 8)
////                                                .padding(.vertical, 3)
////                                                .background(Color(.tertiarySystemFill))
////                                                .clipShape(Capsule())
////                                        }
////                                    }
////                                    .buttonStyle(.plain)
////
////                                    Button {
////                                        withAnimation(.snappy(duration: 0.2)) {
////                                            if platformTitle == "Saved" {
////                                                viewModel.setSavedForDomain(domainKey, platform: nil, saved: false)
////                                            } else {
////                                                viewModel.setSavedForDomain(domainKey, platform: platformTitle, saved: !allInDomainSaved)
////                                            }
////                                        }
////                                    } label: {
////                                        if platformTitle == "Saved" {
////                                            Image(systemName: "trash")
////                                                .font(.caption.weight(.semibold))
////                                                .foregroundStyle(.red)
////                                                .padding(6)
////                                                .background(Color.red.opacity(0.14))
////                                                .clipShape(Circle())
////                                        } else {
////                                            Image(systemName: allInDomainSaved ? "bookmark.fill" : "bookmark.badge.plus")
////                                                .font(.caption.weight(.semibold))
////                                                .foregroundStyle(allInDomainSaved ? Color.accentColor : .secondary)
////                                                .padding(6)
////                                                .background(allInDomainSaved ? Color.accentColor.opacity(0.16) : Color(.tertiarySystemFill))
////                                                .clipShape(Circle())
////                                        }
////                                    }
////                                    .buttonStyle(.plain)
////                                }
////                                .padding(.horizontal, 12)
////                                .padding(.vertical, 10)
////                                .background(Color(.secondarySystemGroupedBackground))
////                                .clipShape(RoundedRectangle(cornerRadius: 10))
////
////                                if !isCollapsed {
////                                    ForEach(domainItems) { item in
////                                        NavigationLink(
////                                            destination: TestHeuristicDetailView(
////                                                heuristic: item,
////                                                viewModel: viewModel,
////                                                siblings: visibleItems
////                                            )
////                                        ) {
////                                            TestHeuristicRowView(
////                                                item: item,
////                                                showPlatformBadge: platformTitle == "Saved",
////                                                viewModel: viewModel
////                                            )
////                                        }
////                                        .buttonStyle(.plain)
////                                    }
////                                }
////                            }
////                        }
////                    }
////                    .padding(.horizontal)
////                    .padding(.top, 4)
////                    .padding(.bottom, 88)
////                }
////                .id(selectedDomain ?? "ALL_\(platformTitle)")
////            }
////        }
////        .background(Color(.systemGroupedBackground))
////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
////        .navigationBarTitleDisplayMode(.inline)
////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
////        .toolbar {
////            ToolbarItem(placement: .topBarTrailing) {
////                Menu {
////                    if platformTitle == "Saved" {
////                        Button(role: .destructive) {
////                            showClearPlanConfirm = true
////                        } label: {
////                            Label("Remove All from Test Plan", systemImage: "trash")
////                        }
////                        .disabled(viewModel.savedCases.isEmpty)
////                    } else {
////                        Button {
////                            withAnimation(.snappy(duration: 0.2)) {
////                                viewModel.setSavedForPlatform(platformTitle, saved: true)
////                            }
////                        } label: {
////                            Label("Add All \(platformTitle) Cases to Plan", systemImage: "bookmark.fill")
////                        }
////                        .disabled(viewModel.isAllSavedForPlatform(platformTitle))
////
////                        Button(role: .destructive) {
////                            withAnimation(.snappy(duration: 0.2)) {
////                                viewModel.setSavedForPlatform(platformTitle, saved: false)
////                            }
////                        } label: {
////                            Label("Remove All \(platformTitle) Cases from Plan", systemImage: "bookmark.slash")
////                        }
////                        .disabled(allPlatformItems.allSatisfy { !$0.isSaved })
////
////                        if let activeCategory = selectedDomain {
////                            Divider()
////                            let catSaved = viewModel.isAllSavedForDomain(activeCategory, platform: platformTitle)
////                            Button {
////                                withAnimation(.snappy(duration: 0.2)) {
////                                    viewModel.setSavedForDomain(activeCategory, platform: platformTitle, saved: !catSaved)
////                                }
////                            } label: {
////                                Label(
////                                    catSaved ? "Remove \"\(activeCategory)\" from Plan" : "Add \"\(activeCategory)\" to Plan",
////                                    systemImage: catSaved ? "bookmark.slash" : "bookmark.badge.plus"
////                                )
////                            }
////                        }
////                    }
////                } label: {
////                    Image(systemName: "ellipsis.circle")
////                        .font(.body.weight(.semibold))
////                }
////            }
////        }
////        .confirmationDialog(
////            "Remove all test cases from your Release Run?",
////            isPresented: $showClearPlanConfirm,
////            titleVisibility: .visible
////        ) {
////            Button("Remove All (\(viewModel.savedCases.count))", role: .destructive) {
////                withAnimation(.snappy(duration: 0.2)) {
////                    viewModel.setSavedForPlatform("Saved", saved: false)
////                    selectedDomain = nil
////                }
////            }
////            Button("Cancel", role: .cancel) {}
////        }
////        .sheet(isPresented: $showCategorySheet) {
////            NavigationStack {
////                List {
////                    Button {
////                        selectedDomain = nil
////                        showCategorySheet = false
////                    } label: {
////                        HStack {
////                            Text("All Categories")
////                                .font(.subheadline.weight(.semibold))
////                            Spacer()
////                            Text("\(allPlatformItems.count)")
////                                .font(.caption.monospacedDigit())
////                                .foregroundStyle(.secondary)
////                            if selectedDomain == nil {
////                                Image(systemName: "checkmark")
////                                    .foregroundStyle(Color.accentColor)
////                            }
////                        }
////                    }
////                    .foregroundStyle(.primary)
////
////                    ForEach(sortedDomains, id: \.self) { domain in
////                        let domainList = groupedAll[domain] ?? []
////                        let passedCount = domainList.filter { $0.isCompleted }.count
////                        let isDomainSaved = viewModel.isAllSavedForDomain(
////                            domain,
////                            platform: platformTitle == "Saved" ? nil : platformTitle
////                        )
////
////                        HStack(spacing: 12) {
////                            Button {
////                                selectedDomain = domain
////                                showCategorySheet = false
////                            } label: {
////                                HStack {
////                                    VStack(alignment: .leading, spacing: 2) {
////                                        Text(domain)
////                                            .font(.subheadline.weight(.medium))
////                                        Text("\(passedCount)/\(domainList.count) passed")
////                                            .font(.caption2)
////                                            .foregroundStyle(.secondary)
////                                    }
////                                    Spacer()
////                                    Text("\(domainList.count)")
////                                        .font(.caption.monospacedDigit().weight(.semibold))
////                                        .padding(.horizontal, 8)
////                                        .padding(.vertical, 3)
////                                        .background(Color(.tertiarySystemFill))
////                                        .clipShape(Capsule())
////                                }
////                            }
////                            .buttonStyle(.plain)
////
////                            Button {
////                                if platformTitle == "Saved" {
////                                    viewModel.setSavedForDomain(domain, platform: nil, saved: false)
////                                } else {
////                                    viewModel.setSavedForDomain(domain, platform: platformTitle, saved: !isDomainSaved)
////                                }
////                            } label: {
////                                Image(systemName: platformTitle == "Saved" ? "trash" : (isDomainSaved ? "bookmark.fill" : "bookmark.badge.plus"))
////                                    .foregroundStyle(platformTitle == "Saved" ? .red : (isDomainSaved ? Color.accentColor : .secondary))
////                            }
////                            .buttonStyle(.plain)
////                        }
////                    }
////                }
////                .navigationTitle("\(platformTitle) Categories")
////                .navigationBarTitleDisplayMode(.inline)
////                .toolbar {
////                    ToolbarItem(placement: .topBarTrailing) {
////                        Button("Done") {
////                            showCategorySheet = false
////                        }
////                    }
////                }
////            }
////            .presentationDetents([.medium, .large])
////        }
////    }
////
////    private func categoryChip(
////        title: String,
////        count: Int,
////        isSelected: Bool,
////        action: @escaping () -> Void
////    ) -> some View {
////        Button(action: action) {
////            HStack(spacing: 6) {
////                Text(title)
////                    .font(.caption.weight(.semibold))
////                    .lineLimit(1)
////                Text("\(count)")
////                    .font(.caption2.monospacedDigit())
////                    .padding(.horizontal, 6)
////                    .padding(.vertical, 2)
////                    .background(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.10))
////                    .clipShape(Capsule())
////            }
////            .padding(.horizontal, 12)
////            .padding(.vertical, 8)
////            .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
////            .foregroundStyle(isSelected ? .white : .primary)
////            .clipShape(Capsule())
////        }
////        .buttonStyle(.plain)
////    }
////}
////
////
////
////
////
////
//////import SwiftUI
//////
//////struct CategoryBrowserView: View {
//////    let platformTitle: String
//////    @ObservedObject var viewModel: BreakItViewModel
//////    @State private var localSearch: String = ""
//////    @State private var selectedDomain: String? = nil
//////    @State private var showCategorySheet: Bool = false
//////    @State private var showClearPlanConfirm: Bool = false
//////
//////    var body: some View {
//////        let allPlatformItems = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
//////        let groupedAll = Dictionary(grouping: allPlatformItems) { $0.domain }
//////        let sortedDomains = groupedAll.keys.sorted()
//////
//////        let visibleItems: [TestHeuristic] = {
//////            guard let chosen = selectedDomain, sortedDomains.contains(chosen) else {
//////                return allPlatformItems
//////            }
//////            return groupedAll[chosen] ?? []
//////        }()
//////
//////        let visibleGrouped = Dictionary(grouping: visibleItems) { $0.domain }
//////        let visibleDomains = visibleGrouped.keys.sorted()
//////
//////        VStack(spacing: 0) {
//////            if allPlatformItems.isEmpty {
//////                ContentUnavailableView(
//////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
//////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
//////                    description: Text(
//////                        platformTitle == "Saved"
//////                        ? "Tap 'Add to Release Run' on any test case or add an entire Mobile/Web category."
//////                        : "Try adjusting your search filter."
//////                    )
//////                )
//////            } else {
//////                // Pinned Top Category Bar
//////                if sortedDomains.count > 1 {
//////                    VStack(alignment: .leading, spacing: 8) {
//////                        HStack {
//////                            Text(selectedDomain == nil ? "All Categories (\(sortedDomains.count))" : "Category: \(selectedDomain!)")
//////                                .font(.caption.weight(.semibold))
//////                                .foregroundStyle(.secondary)
//////                                .lineLimit(1)
//////
//////                            Spacer()
//////
//////                            Button {
//////                                showCategorySheet = true
//////                            } label: {
//////                                Label("Browse All", systemImage: "square.grid.2x2")
//////                                    .font(.caption.weight(.semibold))
//////                                    .foregroundStyle(Color.accentColor)
//////                            }
//////                            .buttonStyle(.plain)
//////                        }
//////                        .padding(.horizontal)
//////
//////                        ScrollView(.horizontal, showsIndicators: false) {
//////                            HStack(spacing: 8) {
//////                                categoryChip(
//////                                    title: "All",
//////                                    count: allPlatformItems.count,
//////                                    isSelected: selectedDomain == nil
//////                                ) {
//////                                    withAnimation(.snappy(duration: 0.2)) {
//////                                        selectedDomain = nil
//////                                    }
//////                                }
//////
//////                                ForEach(sortedDomains, id: \.self) { domain in
//////                                    let count = groupedAll[domain]?.count ?? 0
//////                                    categoryChip(
//////                                        title: domain,
//////                                        count: count,
//////                                        isSelected: selectedDomain == domain
//////                                    ) {
//////                                        withAnimation(.snappy(duration: 0.2)) {
//////                                            selectedDomain = (selectedDomain == domain) ? nil : domain
//////                                        }
//////                                    }
//////                                }
//////                            }
//////                            .padding(.horizontal)
//////                        }
//////                    }
//////                    .padding(.vertical, 10)
//////                    .background(Color(.systemGroupedBackground))
//////                }
//////
//////                // Filtered Test Case List
//////                ScrollView {
//////                    LazyVStack(alignment: .leading, spacing: 12) {
//////                        ForEach(visibleDomains, id: \.self) { domainKey in
//////                            let domainItems = visibleGrouped[domainKey] ?? []
//////                            let sectionKey = "\(platformTitle)_\(domainKey)"
//////                            let isCollapsed = selectedDomain == nil && viewModel.collapsedSections.contains(sectionKey)
//////                            let allInDomainSaved = viewModel.isAllSavedForDomain(
//////                                domainKey,
//////                                platform: platformTitle == "Saved" ? nil : platformTitle
//////                            )
//////
//////                            VStack(alignment: .leading, spacing: 10) {
//////                                HStack(spacing: 8) {
//////                                    Button {
//////                                        if selectedDomain != nil {
//////                                            withAnimation(.snappy(duration: 0.2)) {
//////                                                selectedDomain = nil
//////                                            }
//////                                        } else {
//////                                            withAnimation(.snappy(duration: 0.2)) {
//////                                                viewModel.toggleSection(sectionKey)
//////                                            }
//////                                        }
//////                                    } label: {
//////                                        HStack(spacing: 8) {
//////                                            Image(systemName: selectedDomain != nil ? "line.3.horizontal.decrease.circle.fill" : (isCollapsed ? "chevron.right" : "chevron.down"))
//////                                                .font(.caption.bold())
//////                                                .foregroundStyle(selectedDomain != nil ? Color.accentColor : .secondary)
//////
//////                                            Text(domainKey)
//////                                                .font(.subheadline.bold())
//////                                                .foregroundStyle(.primary)
//////                                                .lineLimit(1)
//////
//////                                            Spacer()
//////
//////                                            Text("\(domainItems.count)")
//////                                                .font(.caption2.monospacedDigit().weight(.semibold))
//////                                                .foregroundStyle(.secondary)
//////                                                .padding(.horizontal, 8)
//////                                                .padding(.vertical, 3)
//////                                                .background(Color(.tertiarySystemFill))
//////                                                .clipShape(Capsule())
//////                                        }
//////                                    }
//////                                    .buttonStyle(.plain)
//////
//////                                    // Bulk Add / Remove Category Button
//////                                    Button {
//////                                        withAnimation(.snappy(duration: 0.2)) {
//////                                            if platformTitle == "Saved" {
//////                                                viewModel.setSavedForDomain(domainKey, platform: nil, saved: false)
//////                                            } else {
//////                                                viewModel.setSavedForDomain(domainKey, platform: platformTitle, saved: !allInDomainSaved)
//////                                            }
//////                                        }
//////                                    } label: {
//////                                        if platformTitle == "Saved" {
//////                                            Image(systemName: "trash")
//////                                                .font(.caption.weight(.semibold))
//////                                                .foregroundStyle(.red)
//////                                                .padding(6)
//////                                                .background(Color.red.opacity(0.14))
//////                                                .clipShape(Circle())
//////                                        } else {
//////                                            Image(systemName: allInDomainSaved ? "bookmark.fill" : "bookmark.badge.plus")
//////                                                .font(.caption.weight(.semibold))
//////                                                .foregroundStyle(allInDomainSaved ? Color.accentColor : .secondary)
//////                                                .padding(6)
//////                                                .background(allInDomainSaved ? Color.accentColor.opacity(0.16) : Color(.tertiarySystemFill))
//////                                                .clipShape(Circle())
//////                                        }
//////                                    }
//////                                    .buttonStyle(.plain)
//////                                    .accessibilityLabel(
//////                                        platformTitle == "Saved"
//////                                        ? "Remove all \(domainKey) test cases from plan"
//////                                        : (allInDomainSaved ? "Remove all \(domainKey) from test plan" : "Add all \(domainKey) to test plan")
//////                                    )
//////                                }
//////                                .padding(.horizontal, 12)
//////                                .padding(.vertical, 10)
//////                                .background(Color(.secondarySystemGroupedBackground))
//////                                .clipShape(RoundedRectangle(cornerRadius: 10))
//////
//////                                if !isCollapsed {
//////                                    ForEach(domainItems) { item in
//////                                        NavigationLink(
//////                                            destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
//////                                        ) {
//////                                            TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
//////                                        }
//////                                        .buttonStyle(.plain)
//////                                    }
//////                                }
//////                            }
//////                        }
//////                    }
//////                    .padding(.horizontal)
//////                    .padding(.top, 4)
//////                    .padding(.bottom, 88)
//////                }
//////                .id(selectedDomain ?? "ALL_\(platformTitle)")
//////            }
//////        }
//////        .background(Color(.systemGroupedBackground))
//////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
//////        .navigationBarTitleDisplayMode(.inline)
//////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
//////        .toolbar {
//////            ToolbarItem(placement: .topBarTrailing) {
//////                Menu {
//////                    if platformTitle == "Saved" {
//////                        Button(role: .destructive) {
//////                            showClearPlanConfirm = true
//////                        } label: {
//////                            Label("Remove All from Test Plan", systemImage: "trash")
//////                        }
//////                        .disabled(viewModel.savedCases.isEmpty)
//////                    } else {
//////                        Button {
//////                            withAnimation(.snappy(duration: 0.2)) {
//////                                viewModel.setSavedForPlatform(platformTitle, saved: true)
//////                            }
//////                        } label: {
//////                            Label("Add All \(platformTitle) Cases to Plan", systemImage: "bookmark.fill")
//////                        }
//////                        .disabled(viewModel.isAllSavedForPlatform(platformTitle))
//////
//////                        Button(role: .destructive) {
//////                            withAnimation(.snappy(duration: 0.2)) {
//////                                viewModel.setSavedForPlatform(platformTitle, saved: false)
//////                            }
//////                        } label: {
//////                            Label("Remove All \(platformTitle) Cases from Plan", systemImage: "bookmark.slash")
//////                        }
//////                        .disabled(allPlatformItems.allSatisfy { !$0.isSaved })
//////
//////                        if let activeCategory = selectedDomain {
//////                            Divider()
//////                            let catSaved = viewModel.isAllSavedForDomain(activeCategory, platform: platformTitle)
//////                            Button {
//////                                withAnimation(.snappy(duration: 0.2)) {
//////                                    viewModel.setSavedForDomain(activeCategory, platform: platformTitle, saved: !catSaved)
//////                                }
//////                            } label: {
//////                                Label(
//////                                    catSaved ? "Remove \"\(activeCategory)\" from Plan" : "Add \"\(activeCategory)\" to Plan",
//////                                    systemImage: catSaved ? "bookmark.slash" : "bookmark.badge.plus"
//////                                )
//////                            }
//////                        }
//////                    }
//////                } label: {
//////                    Image(systemName: "ellipsis.circle")
//////                        .font(.body.weight(.semibold))
//////                }
//////            }
//////        }
//////        .confirmationDialog(
//////            "Remove all test cases from your Release Run?",
//////            isPresented: $showClearPlanConfirm,
//////            titleVisibility: .visible
//////        ) {
//////            Button("Remove All (\(viewModel.savedCases.count))", role: .destructive) {
//////                withAnimation(.snappy(duration: 0.2)) {
//////                    viewModel.setSavedForPlatform("Saved", saved: false)
//////                    selectedDomain = nil
//////                }
//////            }
//////            Button("Cancel", role: .cancel) {}
//////        }
//////        .sheet(isPresented: $showCategorySheet) {
//////            NavigationStack {
//////                List {
//////                    Button {
//////                        selectedDomain = nil
//////                        showCategorySheet = false
//////                    } label: {
//////                        HStack {
//////                            Text("All Categories")
//////                                .font(.subheadline.weight(.semibold))
//////                            Spacer()
//////                            Text("\(allPlatformItems.count)")
//////                                .font(.caption.monospacedDigit())
//////                                .foregroundStyle(.secondary)
//////                            if selectedDomain == nil {
//////                                Image(systemName: "checkmark")
//////                                    .foregroundStyle(Color.accentColor)
//////                            }
//////                        }
//////                    }
//////                    .foregroundStyle(.primary)
//////
//////                    ForEach(sortedDomains, id: \.self) { domain in
//////                        let domainList = groupedAll[domain] ?? []
//////                        let passedCount = domainList.filter { $0.isCompleted }.count
//////                        let isDomainSaved = viewModel.isAllSavedForDomain(
//////                            domain,
//////                            platform: platformTitle == "Saved" ? nil : platformTitle
//////                        )
//////
//////                        HStack(spacing: 12) {
//////                            Button {
//////                                selectedDomain = domain
//////                                showCategorySheet = false
//////                            } label: {
//////                                HStack {
//////                                    VStack(alignment: .leading, spacing: 2) {
//////                                        Text(domain)
//////                                            .font(.subheadline.weight(.medium))
//////                                        Text("\(passedCount)/\(domainList.count) passed")
//////                                            .font(.caption2)
//////                                            .foregroundStyle(.secondary)
//////                                    }
//////                                    Spacer()
//////                                    Text("\(domainList.count)")
//////                                        .font(.caption.monospacedDigit().weight(.semibold))
//////                                        .padding(.horizontal, 8)
//////                                        .padding(.vertical, 3)
//////                                        .background(Color(.tertiarySystemFill))
//////                                        .clipShape(Capsule())
//////                                }
//////                            }
//////                            .buttonStyle(.plain)
//////
//////                            Button {
//////                                if platformTitle == "Saved" {
//////                                    viewModel.setSavedForDomain(domain, platform: nil, saved: false)
//////                                } else {
//////                                    viewModel.setSavedForDomain(domain, platform: platformTitle, saved: !isDomainSaved)
//////                                }
//////                            } label: {
//////                                Image(systemName: platformTitle == "Saved" ? "trash" : (isDomainSaved ? "bookmark.fill" : "bookmark.badge.plus"))
//////                                    .foregroundStyle(platformTitle == "Saved" ? .red : (isDomainSaved ? Color.accentColor : .secondary))
//////                            }
//////                            .buttonStyle(.plain)
//////                        }
//////                    }
//////                }
//////                .navigationTitle("\(platformTitle) Categories")
//////                .navigationBarTitleDisplayMode(.inline)
//////                .toolbar {
//////                    ToolbarItem(placement: .topBarTrailing) {
//////                        Button("Done") {
//////                            showCategorySheet = false
//////                        }
//////                    }
//////                }
//////            }
//////            .presentationDetents([.medium, .large])
//////        }
//////    }
//////
//////    private func categoryChip(
//////        title: String,
//////        count: Int,
//////        isSelected: Bool,
//////        action: @escaping () -> Void
//////    ) -> some View {
//////        Button(action: action) {
//////            HStack(spacing: 6) {
//////                Text(title)
//////                    .font(.caption.weight(.semibold))
//////                    .lineLimit(1)
//////                Text("\(count)")
//////                    .font(.caption2.monospacedDigit())
//////                    .padding(.horizontal, 6)
//////                    .padding(.vertical, 2)
//////                    .background(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.10))
//////                    .clipShape(Capsule())
//////            }
//////            .padding(.horizontal, 12)
//////            .padding(.vertical, 8)
//////            .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
//////            .foregroundStyle(isSelected ? .white : .primary)
//////            .clipShape(Capsule())
//////        }
//////        .buttonStyle(.plain)
//////    }
//////}
//////
//////
//////
//////
//////
////////import SwiftUI
////////
////////struct CategoryBrowserView: View {
////////    let platformTitle: String
////////    @ObservedObject var viewModel: BreakItViewModel
////////    @State private var localSearch: String = ""
////////    @State private var selectedDomain: String? = nil
////////    @State private var showCategorySheet: Bool = false
////////
////////    var body: some View {
////////        let allPlatformItems = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
////////        let groupedAll = Dictionary(grouping: allPlatformItems) { $0.domain }
////////        let sortedDomains = groupedAll.keys.sorted()
////////
////////        let visibleItems: [TestHeuristic] = {
////////            guard let chosen = selectedDomain, sortedDomains.contains(chosen) else {
////////                return allPlatformItems
////////            }
////////            return groupedAll[chosen] ?? []
////////        }()
////////
////////        let visibleGrouped = Dictionary(grouping: visibleItems) { $0.domain }
////////        let visibleDomains = visibleGrouped.keys.sorted()
////////
////////        VStack(spacing: 0) {
////////            if allPlatformItems.isEmpty {
////////                ContentUnavailableView(
////////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
////////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
////////                    description: Text(
////////                        platformTitle == "Saved"
////////                        ? "Tap 'Add to Release Run' on any test case to build your release checklist."
////////                        : "Try adjusting your search filter."
////////                    )
////////                )
////////            } else {
////////                // Pinned Top Category Bar (Always visible above the scroll list)
////////                if sortedDomains.count > 1 {
////////                    VStack(alignment: .leading, spacing: 8) {
////////                        HStack {
////////                            Text(selectedDomain == nil ? "All Categories (\(sortedDomains.count))" : "Category: \(selectedDomain!)")
////////                                .font(.caption.weight(.semibold))
////////                                .foregroundStyle(.secondary)
////////                                .lineLimit(1)
////////
////////                            Spacer()
////////
////////                            Button {
////////                                showCategorySheet = true
////////                            } label: {
////////                                Label("Browse All", systemImage: "square.grid.2x2")
////////                                    .font(.caption.weight(.semibold))
////////                                    .foregroundStyle(Color.accentColor)
////////                            }
////////                            .buttonStyle(.plain)
////////                        }
////////                        .padding(.horizontal)
////////
////////                        ScrollView(.horizontal, showsIndicators: false) {
////////                            HStack(spacing: 8) {
////////                                // "All" reset chip
////////                                categoryChip(
////////                                    title: "All",
////////                                    count: allPlatformItems.count,
////////                                    isSelected: selectedDomain == nil
////////                                ) {
////////                                    withAnimation(.snappy(duration: 0.2)) {
////////                                        selectedDomain = nil
////////                                    }
////////                                }
////////
////////                                // One chip per domain
////////                                ForEach(sortedDomains, id: \.self) { domain in
////////                                    let count = groupedAll[domain]?.count ?? 0
////////                                    categoryChip(
////////                                        title: domain,
////////                                        count: count,
////////                                        isSelected: selectedDomain == domain
////////                                    ) {
////////                                        withAnimation(.snappy(duration: 0.2)) {
////////                                            selectedDomain = (selectedDomain == domain) ? nil : domain
////////                                        }
////////                                    }
////////                                }
////////                            }
////////                            .padding(.horizontal)
////////                        }
////////                    }
////////                    .padding(.vertical, 10)
////////                    .background(Color(.systemGroupedBackground))
////////                }
////////
////////                // Filtered Test Case List (resets to top automatically when selectedDomain changes)
////////                ScrollView {
////////                    LazyVStack(alignment: .leading, spacing: 12) {
////////                        ForEach(visibleDomains, id: \.self) { domainKey in
////////                            let domainItems = visibleGrouped[domainKey] ?? []
////////                            let sectionKey = "\(platformTitle)_\(domainKey)"
////////                            let isCollapsed = selectedDomain == nil && viewModel.collapsedSections.contains(sectionKey)
////////
////////                            VStack(alignment: .leading, spacing: 10) {
////////                                Button {
////////                                    if selectedDomain != nil {
////////                                        withAnimation(.snappy(duration: 0.2)) {
////////                                            selectedDomain = nil
////////                                        }
////////                                    } else {
////////                                        withAnimation(.snappy(duration: 0.2)) {
////////                                            viewModel.toggleSection(sectionKey)
////////                                        }
////////                                    }
////////                                } label: {
////////                                    HStack(spacing: 8) {
////////                                        Image(systemName: selectedDomain != nil ? "line.3.horizontal.decrease.circle.fill" : (isCollapsed ? "chevron.right" : "chevron.down"))
////////                                            .font(.caption.bold())
////////                                            .foregroundStyle(selectedDomain != nil ? Color.accentColor : .secondary)
////////
////////                                        Text(domainKey)
////////                                            .font(.subheadline.bold())
////////                                            .foregroundStyle(.primary)
////////
////////                                        Spacer()
////////
////////                                        if selectedDomain != nil {
////////                                            Text("Show All")
////////                                                .font(.caption2.weight(.semibold))
////////                                                .foregroundStyle(Color.accentColor)
////////                                        }
////////
////////                                        Text("\(domainItems.count)")
////////                                            .font(.caption2.monospacedDigit().weight(.semibold))
////////                                            .foregroundStyle(.secondary)
////////                                            .padding(.horizontal, 8)
////////                                            .padding(.vertical, 3)
////////                                            .background(Color(.tertiarySystemFill))
////////                                            .clipShape(Capsule())
////////                                    }
////////                                    .padding(.horizontal, 12)
////////                                    .padding(.vertical, 10)
////////                                    .background(Color(.secondarySystemGroupedBackground))
////////                                    .clipShape(RoundedRectangle(cornerRadius: 10))
////////                                }
////////                                .buttonStyle(.plain)
////////
////////                                if !isCollapsed {
////////                                    ForEach(domainItems) { item in
////////                                        NavigationLink(
////////                                            destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////                                        ) {
////////                                            TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
////////                                        }
////////                                        .buttonStyle(.plain)
////////                                    }
////////                                }
////////                            }
////////                        }
////////                    }
////////                    .padding(.horizontal)
////////                    .padding(.top, 4)
////////                    .padding(.bottom, 88)
////////                }
////////                .id(selectedDomain ?? "ALL_\(platformTitle)")
////////            }
////////        }
////////        .background(Color(.systemGroupedBackground))
////////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
////////        .navigationBarTitleDisplayMode(.inline)
////////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
////////        .sheet(isPresented: $showCategorySheet) {
////////            NavigationStack {
////////                List {
////////                    Button {
////////                        selectedDomain = nil
////////                        showCategorySheet = false
////////                    } label: {
////////                        HStack {
////////                            Text("All Categories")
////////                                .font(.subheadline.weight(.semibold))
////////                            Spacer()
////////                            Text("\(allPlatformItems.count)")
////////                                .font(.caption.monospacedDigit())
////////                                .foregroundStyle(.secondary)
////////                            if selectedDomain == nil {
////////                                Image(systemName: "checkmark")
////////                                    .foregroundStyle(Color.accentColor)
////////                            }
////////                        }
////////                    }
////////                    .foregroundStyle(.primary)
////////
////////                    ForEach(sortedDomains, id: \.self) { domain in
////////                        let domainList = groupedAll[domain] ?? []
////////                        let passedCount = domainList.filter { $0.isCompleted }.count
////////                        Button {
////////                            selectedDomain = domain
////////                            showCategorySheet = false
////////                        } label: {
////////                            HStack {
////////                                VStack(alignment: .leading, spacing: 2) {
////////                                    Text(domain)
////////                                        .font(.subheadline.weight(.medium))
////////                                    Text("\(passedCount)/\(domainList.count) passed")
////////                                        .font(.caption2)
////////                                        .foregroundStyle(.secondary)
////////                                }
////////                                Spacer()
////////                                Text("\(domainList.count)")
////////                                    .font(.caption.monospacedDigit().weight(.semibold))
////////                                    .padding(.horizontal, 8)
////////                                    .padding(.vertical, 3)
////////                                    .background(Color(.tertiarySystemFill))
////////                                    .clipShape(Capsule())
////////                                if selectedDomain == domain {
////////                                    Image(systemName: "checkmark")
////////                                        .foregroundStyle(Color.accentColor)
////////                                }
////////                            }
////////                        }
////////                        .foregroundStyle(.primary)
////////                    }
////////                }
////////                .navigationTitle("\(platformTitle) Categories")
////////                .navigationBarTitleDisplayMode(.inline)
////////                .toolbar {
////////                    ToolbarItem(placement: .topBarTrailing) {
////////                        Button("Done") {
////////                            showCategorySheet = false
////////                        }
////////                    }
////////                }
////////            }
////////            .presentationDetents([.medium, .large])
////////        }
////////    }
////////
////////    private func categoryChip(
////////        title: String,
////////        count: Int,
////////        isSelected: Bool,
////////        action: @escaping () -> Void
////////    ) -> some View {
////////        Button(action: action) {
////////            HStack(spacing: 6) {
////////                Text(title)
////////                    .font(.caption.weight(.semibold))
////////                    .lineLimit(1)
////////                Text("\(count)")
////////                    .font(.caption2.monospacedDigit())
////////                    .padding(.horizontal, 6)
////////                    .padding(.vertical, 2)
////////                    .background(isSelected ? Color.white.opacity(0.22) : Color.white.opacity(0.10))
////////                    .clipShape(Capsule())
////////            }
////////            .padding(.horizontal, 12)
////////            .padding(.vertical, 8)
////////            .background(isSelected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
////////            .foregroundStyle(isSelected ? .white : .primary)
////////            .clipShape(Capsule())
////////        }
////////        .buttonStyle(.plain)
////////    }
////////}
////////
////////
////////
////////
////////
////////
//////////import SwiftUI
//////////
//////////struct CategoryBrowserView: View {
//////////    let platformTitle: String
//////////    @ObservedObject var viewModel: BreakItViewModel
//////////    @State private var localSearch: String = ""
//////////
//////////    var body: some View {
//////////        let items = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
//////////        let grouped = Dictionary(grouping: items) { $0.domain }
//////////        let sortedDomains = grouped.keys.sorted()
//////////
//////////        VStack(spacing: 0) {
//////////            if items.isEmpty {
//////////                ContentUnavailableView(
//////////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
//////////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
//////////                    description: Text(
//////////                        platformTitle == "Saved"
//////////                        ? "Tap 'Add to Release Run' on any test case to build your release checklist."
//////////                        : "Try adjusting your search filter."
//////////                    )
//////////                )
//////////            } else {
//////////                ScrollViewReader { proxy in
//////////                    ScrollView {
//////////                        VStack(alignment: .leading, spacing: 14) {
//////////                            if sortedDomains.count > 1 {
//////////                                VStack(alignment: .leading, spacing: 8) {
//////////                                    HStack {
//////////                                        Text("Categories (\(sortedDomains.count))")
//////////                                            .font(.caption.weight(.semibold))
//////////                                            .foregroundStyle(.secondary)
//////////                                        Spacer()
//////////                                        Text("Tap to jump")
//////////                                            .font(.caption2)
//////////                                            .foregroundStyle(.secondary)
//////////                                    }
//////////
//////////                                    ScrollView(.horizontal, showsIndicators: false) {
//////////                                        HStack(spacing: 8) {
//////////                                            ForEach(sortedDomains, id: \.self) { domain in
//////////                                                let count = grouped[domain]?.count ?? 0
//////////                                                Button {
//////////                                                    let sectionKey = "\(platformTitle)_\(domain)"
//////////                                                    if viewModel.collapsedSections.contains(sectionKey) {
//////////                                                        viewModel.toggleSection(sectionKey)
//////////                                                    }
//////////                                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
//////////                                                        withAnimation(.easeInOut(duration: 0.25)) {
//////////                                                            proxy.scrollTo("cat_\(domain)", anchor: .top)
//////////                                                        }
//////////                                                    }
//////////                                                } label: {
//////////                                                    HStack(spacing: 6) {
//////////                                                        Text(domain)
//////////                                                            .font(.caption.weight(.semibold))
//////////                                                            .lineLimit(1)
//////////                                                        Text("\(count)")
//////////                                                            .font(.caption2.monospacedDigit())
//////////                                                            .padding(.horizontal, 6)
//////////                                                            .padding(.vertical, 2)
//////////                                                            .background(Color.white.opacity(0.12))
//////////                                                            .clipShape(Capsule())
//////////                                                    }
//////////                                                    .padding(.horizontal, 12)
//////////                                                    .padding(.vertical, 8)
//////////                                                    .background(Color(.secondarySystemGroupedBackground))
//////////                                                    .foregroundStyle(.primary)
//////////                                                    .clipShape(Capsule())
//////////                                                }
//////////                                                .buttonStyle(.plain)
//////////                                            }
//////////                                        }
//////////                                    }
//////////                                }
//////////                            }
//////////
//////////                            LazyVStack(alignment: .leading, spacing: 12) {
//////////                                ForEach(sortedDomains, id: \.self) { domainKey in
//////////                                    let domainItems = grouped[domainKey] ?? []
//////////                                    let sectionKey = "\(platformTitle)_\(domainKey)"
//////////                                    let isCollapsed = viewModel.collapsedSections.contains(sectionKey)
//////////
//////////                                    VStack(alignment: .leading, spacing: 10) {
//////////                                        Button {
//////////                                            withAnimation(.snappy(duration: 0.2)) {
//////////                                                viewModel.toggleSection(sectionKey)
//////////                                            }
//////////                                        } label: {
//////////                                            HStack(spacing: 8) {
//////////                                                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
//////////                                                    .font(.caption.bold())
//////////                                                    .foregroundStyle(.secondary)
//////////                                                Text(domainKey)
//////////                                                    .font(.subheadline.bold())
//////////                                                    .foregroundStyle(.primary)
//////////                                                Spacer()
//////////                                                Text("\(domainItems.count)")
//////////                                                    .font(.caption2.monospacedDigit().weight(.semibold))
//////////                                                    .foregroundStyle(.secondary)
//////////                                                    .padding(.horizontal, 8)
//////////                                                    .padding(.vertical, 3)
//////////                                                    .background(Color(.tertiarySystemFill))
//////////                                                    .clipShape(Capsule())
//////////                                            }
//////////                                            .padding(.horizontal, 12)
//////////                                            .padding(.vertical, 10)
//////////                                            .background(Color(.secondarySystemGroupedBackground))
//////////                                            .clipShape(RoundedRectangle(cornerRadius: 10))
//////////                                        }
//////////                                        .buttonStyle(.plain)
//////////                                        .id("cat_\(domainKey)")
//////////
//////////                                        if !isCollapsed {
//////////                                            ForEach(domainItems) { item in
//////////                                                NavigationLink(
//////////                                                    destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
//////////                                                ) {
//////////                                                    TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
//////////                                                }
//////////                                                .buttonStyle(.plain)
//////////                                            }
//////////                                        }
//////////                                    }
//////////                                }
//////////                            }
//////////                        }
//////////                        .padding(.horizontal)
//////////                        .padding(.top, 8)
//////////                        .padding(.bottom, 88)
//////////                    }
//////////                }
//////////            }
//////////        }
//////////        .background(Color(.systemGroupedBackground))
//////////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
//////////        .navigationBarTitleDisplayMode(.inline)
//////////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
//////////    }
//////////}
//////////
//////////
//////////
//////////
//////////
////////////import SwiftUI
////////////
////////////struct CategoryBrowserView: View {
////////////    let platformTitle: String
////////////    @ObservedObject var viewModel: BreakItViewModel
////////////    @State private var localSearch: String = ""
////////////
////////////    var body: some View {
////////////        let items = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
////////////        let grouped = Dictionary(grouping: items) { $0.domain }
////////////        let sortedDomains = grouped.keys.sorted()
////////////
////////////        VStack(spacing: 0) {
////////////            if items.isEmpty {
////////////                ContentUnavailableView(
////////////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
////////////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
////////////                    description: Text(
////////////                        platformTitle == "Saved"
////////////                        ? "Tap 'Add to Release Run' on any test case to build your release checklist."
////////////                        : "Try adjusting your search filter."
////////////                    )
////////////                )
////////////            } else {
////////////                ScrollViewReader { proxy in
////////////                    ScrollView {
////////////                        VStack(spacing: 14) {
////////////                            if sortedDomains.count > 1 {
////////////                                VStack(alignment: .leading, spacing: 8) {
////////////                                    HStack {
////////////                                        Text("Categories (\(sortedDomains.count))")
////////////                                            .font(.caption.weight(.semibold))
////////////                                            .foregroundStyle(.secondary)
////////////                                        Spacer()
////////////                                        Text("Tap to jump")
////////////                                            .font(.caption2)
////////////                                            .foregroundStyle(.secondary)
////////////                                    }
////////////                                    .padding(.horizontal)
////////////
////////////                                    ScrollView(.horizontal, showsIndicators: false) {
////////////                                        HStack(spacing: 8) {
////////////                                            ForEach(sortedDomains, id: \.self) { domain in
////////////                                                let count = grouped[domain]?.count ?? 0
////////////                                                Button {
////////////                                                    jumpToCategory(domain, proxy: proxy)
////////////                                                } label: {
////////////                                                    HStack(spacing: 6) {
////////////                                                        Text(domain)
////////////                                                            .font(.caption.weight(.semibold))
////////////                                                            .lineLimit(1)
////////////                                                        Text("\(count)")
////////////                                                            .font(.caption2.monospacedDigit())
////////////                                                            .padding(.horizontal, 6)
////////////                                                            .padding(.vertical, 2)
////////////                                                            .background(Color.white.opacity(0.12))
////////////                                                            .clipShape(Capsule())
////////////                                                    }
////////////                                                    .padding(.horizontal, 12)
////////////                                                    .padding(.vertical, 8)
////////////                                                    .background(Color(.secondarySystemGroupedBackground))
////////////                                                    .foregroundStyle(.primary)
////////////                                                    .clipShape(Capsule())
////////////                                                }
////////////                                                .buttonStyle(.plain)
////////////                                            }
////////////                                        }
////////////                                        .padding(.horizontal)
////////////                                    }
////////////                                }
////////////                            }
////////////
////////////                            LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
////////////                                ForEach(sortedDomains, id: \.self) { domainKey in
////////////                                    let domainItems = grouped[domainKey] ?? []
////////////                                    let sectionKey = "\(platformTitle)_\(domainKey)"
////////////                                    let isCollapsed = viewModel.collapsedSections.contains(sectionKey)
////////////
////////////                                    Section {
////////////                                        if !isCollapsed {
////////////                                            ForEach(domainItems) { item in
////////////                                                NavigationLink(
////////////                                                    destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////////                                                ) {
////////////                                                    TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
////////////                                                }
////////////                                                .buttonStyle(.plain)
////////////                                            }
////////////                                        }
////////////                                    } header: {
////////////                                        Button {
////////////                                            withAnimation(.snappy(duration: 0.2)) {
////////////                                                viewModel.toggleSection(sectionKey)
////////////                                            }
////////////                                        } label: {
////////////                                            HStack(spacing: 8) {
////////////                                                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
////////////                                                    .font(.caption.bold())
////////////                                                    .foregroundStyle(.secondary)
////////////                                                Text(domainKey)
////////////                                                    .font(.subheadline.bold())
////////////                                                    .foregroundStyle(.primary)
////////////                                                Spacer()
////////////                                                Text("\(domainItems.count)")
////////////                                                    .font(.caption2.monospacedDigit().weight(.semibold))
////////////                                                    .foregroundStyle(.secondary)
////////////                                                    .padding(.horizontal, 8)
////////////                                                    .padding(.vertical, 3)
////////////                                                    .background(Color(.tertiarySystemFill))
////////////                                                    .clipShape(Capsule())
////////////                                            }
////////////                                            .padding(.horizontal, 12)
////////////                                            .padding(.vertical, 10)
////////////                                            .background(.regularMaterial)
////////////                                            .clipShape(RoundedRectangle(cornerRadius: 10))
////////////                                        }
////////////                                        .buttonStyle(.plain)
////////////                                        .id(domainKey)
////////////                                    }
////////////                                }
////////////                            }
////////////                            .padding(.horizontal)
////////////                        }
////////////                        .padding(.top, 8)
////////////                        .padding(.bottom, 88)
////////////                    }
////////////                }
////////////            }
////////////        }
////////////        .background(Color(.systemGroupedBackground))
////////////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
////////////        .navigationBarTitleDisplayMode(.inline)
////////////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
////////////    }
////////////
////////////    private func jumpToCategory(_ domain: String, proxy: ScrollViewProxy) {
////////////        let sectionKey = "\(platformTitle)_\(domain)"
////////////        let wasCollapsed = viewModel.collapsedSections.contains(sectionKey)
////////////        if wasCollapsed {
////////////            viewModel.toggleSection(sectionKey)
////////////        }
////////////
////////////        let delay: TimeInterval = wasCollapsed ? 0.08 : 0.0
////////////        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
////////////            withAnimation(.snappy(duration: 0.25)) {
////////////                proxy.scrollTo(domain, anchor: .top)
////////////            }
////////////        }
////////////    }
////////////}
////////////
////////////
////////////
////////////
////////////
//////////////import SwiftUI
//////////////
//////////////struct CategoryBrowserView: View {
//////////////    let platformTitle: String
//////////////    @ObservedObject var viewModel: BreakItViewModel
//////////////    @State private var localSearch: String = ""
//////////////
//////////////    var body: some View {
//////////////        let items = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
//////////////        let grouped = Dictionary(grouping: items) { $0.domain }
//////////////        let sortedDomains = grouped.keys.sorted()
//////////////
//////////////        VStack(spacing: 0) {
//////////////            if items.isEmpty {
//////////////                ContentUnavailableView(
//////////////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
//////////////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
//////////////                    description: Text(
//////////////                        platformTitle == "Saved"
//////////////                        ? "Tap 'Add to Release Run' on any test case to build your release checklist."
//////////////                        : "Try adjusting your search filter."
//////////////                    )
//////////////                )
//////////////            } else {
//////////////                ScrollViewReader { proxy in
//////////////                    ScrollView {
//////////////                        VStack(spacing: 14) {
//////////////                            // Industry-standard discoverability bar: shows all categories on screen & jumps directly
//////////////                            if sortedDomains.count > 1 {
//////////////                                VStack(alignment: .leading, spacing: 8) {
//////////////                                    HStack {
//////////////                                        Text("Categories (\(sortedDomains.count))")
//////////////                                            .font(.caption.weight(.semibold))
//////////////                                            .foregroundStyle(.secondary)
//////////////                                        Spacer()
//////////////                                        Text("Tap to jump")
//////////////                                            .font(.caption2)
//////////////                                            .foregroundStyle(.secondary)
//////////////                                    }
//////////////                                    .padding(.horizontal)
//////////////
//////////////                                    ScrollView(.horizontal, showsIndicators: false) {
//////////////                                        HStack(spacing: 8) {
//////////////                                            ForEach(sortedDomains, id: \.self) { domain in
//////////////                                                let count = grouped[domain]?.count ?? 0
//////////////                                                Button {
//////////////                                                    let sectionKey = "\(platformTitle)_\(domain)"
//////////////                                                    if viewModel.collapsedSections.contains(sectionKey) {
//////////////                                                        viewModel.toggleSection(sectionKey)
//////////////                                                    }
//////////////                                                    withAnimation(.snappy(duration: 0.25)) {
//////////////                                                        proxy.scrollTo(domain, anchor: .top)
//////////////                                                    }
//////////////                                                } label: {
//////////////                                                    HStack(spacing: 6) {
//////////////                                                        Text(domain)
//////////////                                                            .font(.caption.weight(.semibold))
//////////////                                                            .lineLimit(1)
//////////////                                                        Text("\(count)")
//////////////                                                            .font(.caption2.monospacedDigit())
//////////////                                                            .padding(.horizontal, 6)
//////////////                                                            .padding(.vertical, 2)
//////////////                                                            .background(Color.white.opacity(0.12))
//////////////                                                            .clipShape(Capsule())
//////////////                                                    }
//////////////                                                    .padding(.horizontal, 12)
//////////////                                                    .padding(.vertical, 8)
//////////////                                                    .background(Color(.secondarySystemGroupedBackground))
//////////////                                                    .foregroundStyle(.primary)
//////////////                                                    .clipShape(Capsule())
//////////////                                                }
//////////////                                                .buttonStyle(.plain)
//////////////                                            }
//////////////                                        }
//////////////                                        .padding(.horizontal)
//////////////                                    }
//////////////                                }
//////////////                            }
//////////////
//////////////                            LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
//////////////                                ForEach(sortedDomains, id: \.self) { domainKey in
//////////////                                    let domainItems = grouped[domainKey] ?? []
//////////////                                    let sectionKey = "\(platformTitle)_\(domainKey)"
//////////////                                    let isCollapsed = viewModel.collapsedSections.contains(sectionKey)
//////////////
//////////////                                    Section {
//////////////                                        if !isCollapsed {
//////////////                                            ForEach(domainItems) { item in
//////////////                                                NavigationLink(
//////////////                                                    destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
//////////////                                                ) {
//////////////                                                    TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
//////////////                                                }
//////////////                                                .buttonStyle(.plain)
//////////////                                            }
//////////////                                        }
//////////////                                    } header: {
//////////////                                        Button {
//////////////                                            withAnimation(.snappy(duration: 0.2)) {
//////////////                                                viewModel.toggleSection(sectionKey)
//////////////                                            }
//////////////                                        } label: {
//////////////                                            HStack(spacing: 8) {
//////////////                                                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
//////////////                                                    .font(.caption.bold())
//////////////                                                    .foregroundStyle(.secondary)
//////////////                                                Text(domainKey)
//////////////                                                    .font(.subheadline.bold())
//////////////                                                    .foregroundStyle(.primary)
//////////////                                                Spacer()
//////////////                                                Text("\(domainItems.count)")
//////////////                                                    .font(.caption2.monospacedDigit().weight(.semibold))
//////////////                                                    .foregroundStyle(.secondary)
//////////////                                                    .padding(.horizontal, 8)
//////////////                                                    .padding(.vertical, 3)
//////////////                                                    .background(Color(.tertiarySystemFill))
//////////////                                                    .clipShape(Capsule())
//////////////                                            }
//////////////                                            .padding(.horizontal, 12)
//////////////                                            .padding(.vertical, 10)
//////////////                                            .background(.regularMaterial)
//////////////                                            .clipShape(RoundedRectangle(cornerRadius: 10))
//////////////                                        }
//////////////                                        .buttonStyle(.plain)
//////////////                                    }
//////////////                                    .id(domainKey)
//////////////                                }
//////////////                            }
//////////////                            .padding(.horizontal)
//////////////                        }
//////////////                        .padding(.top, 8)
//////////////                        .padding(.bottom, 88)
//////////////                    }
//////////////                }
//////////////            }
//////////////        }
//////////////        .background(Color(.systemGroupedBackground))
//////////////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
//////////////        .navigationBarTitleDisplayMode(.inline)
//////////////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
//////////////    }
//////////////}
//////////////
//////////////
//////////////
//////////////
////////////////import SwiftUI
////////////////
////////////////struct CategoryBrowserView: View {
////////////////    let platformTitle: String
////////////////    @ObservedObject var viewModel: BreakItViewModel
////////////////    @State private var localSearch: String = ""
////////////////
////////////////    var body: some View {
////////////////        let items = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
////////////////        let grouped = Dictionary(grouping: items) { $0.domain }
////////////////        let sortedDomains = grouped.keys.sorted()
////////////////
////////////////        VStack(spacing: 0) {
////////////////            if items.isEmpty {
////////////////                ContentUnavailableView(
////////////////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
////////////////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
////////////////                    description: Text(
////////////////                        platformTitle == "Saved"
////////////////                        ? "Tap 'Add to Release Run' on any test case to build your release checklist."
////////////////                        : "Try adjusting your search filter."
////////////////                    )
////////////////                )
////////////////            } else {
////////////////                ScrollView {
////////////////                    LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
////////////////                        ForEach(sortedDomains, id: \.self) { domainKey in
////////////////                            let domainItems = grouped[domainKey] ?? []
////////////////                            let sectionKey = "\(platformTitle)_\(domainKey)"
////////////////                            let isCollapsed = viewModel.collapsedSections.contains(sectionKey)
////////////////
////////////////                            Section {
////////////////                                if !isCollapsed {
////////////////                                    ForEach(domainItems) { item in
////////////////                                        NavigationLink(
////////////////                                            destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////////////                                        ) {
////////////////                                            TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
////////////////                                        }
////////////////                                        .buttonStyle(.plain)
////////////////                                    }
////////////////                                }
////////////////                            } header: {
////////////////                                Button {
////////////////                                    withAnimation(.snappy(duration: 0.2)) {
////////////////                                        viewModel.toggleSection(sectionKey)
////////////////                                    }
////////////////                                } label: {
////////////////                                    HStack(spacing: 8) {
////////////////                                        Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
////////////////                                            .font(.caption.bold())
////////////////                                            .foregroundStyle(.secondary)
////////////////                                        Text(domainKey)
////////////////                                            .font(.subheadline.bold())
////////////////                                            .foregroundStyle(.primary)
////////////////                                        Spacer()
////////////////                                        Text("\(domainItems.count)")
////////////////                                            .font(.caption2.monospacedDigit().weight(.semibold))
////////////////                                            .foregroundStyle(.secondary)
////////////////                                            .padding(.horizontal, 8)
////////////////                                            .padding(.vertical, 3)
////////////////                                            .background(Color(.tertiarySystemFill))
////////////////                                            .clipShape(Capsule())
////////////////                                    }
////////////////                                    .padding(.horizontal, 12)
////////////////                                    .padding(.vertical, 10)
////////////////                                    .background(.regularMaterial)
////////////////                                    .clipShape(RoundedRectangle(cornerRadius: 10))
////////////////                                }
////////////////                                .buttonStyle(.plain)
////////////////                            }
////////////////                        }
////////////////                    }
////////////////                    .padding()
////////////////                    .padding(.bottom, 84)
////////////////                }
////////////////            }
////////////////        }
////////////////        .background(Color(.systemGroupedBackground))
////////////////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
////////////////        .navigationBarTitleDisplayMode(.inline)
////////////////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
////////////////    }
////////////////}
////////////////
////////////////
////////////////
////////////////
//////////////////import SwiftUI
//////////////////
//////////////////struct CategoryBrowserView: View {
//////////////////    let platformTitle: String
//////////////////    @ObservedObject var viewModel: BreakItViewModel
//////////////////    @State private var localSearch: String = ""
//////////////////
//////////////////    var body: some View {
//////////////////        let items = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
//////////////////        let grouped = Dictionary(grouping: items) { $0.domain }
//////////////////        let sortedDomains = grouped.keys.sorted()
//////////////////
//////////////////        VStack(spacing: 0) {
//////////////////            if items.isEmpty {
//////////////////                ContentUnavailableView(
//////////////////                    platformTitle == "Saved" ? "No Saved Test Cases" : "No \(platformTitle) Test Cases",
//////////////////                    systemImage: platformTitle == "Saved" ? "bookmark" : "magnifyingglass",
//////////////////                    description: Text(
//////////////////                        platformTitle == "Saved"
//////////////////                        ? "Tap 'Add to Release Run' on any test case to build your release checklist."
//////////////////                        : "Try adjusting your search filter."
//////////////////                    )
//////////////////                )
//////////////////            } else {
//////////////////                ScrollView {
//////////////////                    LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
//////////////////                        ForEach(sortedDomains, id: \.self) { domainKey in
//////////////////                            let domainItems = grouped[domainKey] ?? []
//////////////////                            let sectionKey = "\(platformTitle)_\(domainKey)"
//////////////////                            let isCollapsed = viewModel.collapsedSections.contains(sectionKey)
//////////////////
//////////////////                            Section {
//////////////////                                if !isCollapsed {
//////////////////                                    ForEach(domainItems) { item in
//////////////////                                        NavigationLink(
//////////////////                                            destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
//////////////////                                        ) {
//////////////////                                            TestHeuristicRowView(item: item, showPlatformBadge: platformTitle == "Saved")
//////////////////                                        }
//////////////////                                        .buttonStyle(.plain)
//////////////////                                    }
//////////////////                                }
//////////////////                            } header: {
//////////////////                                Button {
//////////////////                                    withAnimation(.snappy(duration: 0.2)) {
//////////////////                                        viewModel.toggleSection(sectionKey)
//////////////////                                    }
//////////////////                                } label: {
//////////////////                                    HStack(spacing: 8) {
//////////////////                                        Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
//////////////////                                            .font(.caption.bold())
//////////////////                                            .foregroundStyle(.secondary)
//////////////////                                        Text(domainKey)
//////////////////                                            .font(.subheadline.bold())
//////////////////                                            .foregroundStyle(.primary)
//////////////////                                        Spacer()
//////////////////                                        Text("\(domainItems.count)")
//////////////////                                            .font(.caption2.monospacedDigit().weight(.semibold))
//////////////////                                            .foregroundStyle(.secondary)
//////////////////                                            .padding(.horizontal, 8)
//////////////////                                            .padding(.vertical, 3)
//////////////////                                            .background(Color(.tertiarySystemFill))
//////////////////                                            .clipShape(Capsule())
//////////////////                                    }
//////////////////                                    .padding(.horizontal, 12)
//////////////////                                    .padding(.vertical, 10)
//////////////////                                    .background(.regularMaterial)
//////////////////                                    .clipShape(RoundedRectangle(cornerRadius: 10))
//////////////////                                }
//////////////////                                .buttonStyle(.plain)
//////////////////                            }
//////////////////                        }
//////////////////                    }
//////////////////                    .padding()
//////////////////                    .padding(.bottom, 84)
//////////////////                }
//////////////////            }
//////////////////        }
//////////////////        .background(Color(.systemGroupedBackground))
//////////////////        .navigationTitle(platformTitle == "Saved" ? "Release Run" : "\(platformTitle) Test Cases")
//////////////////        .navigationBarTitleDisplayMode(.inline)
//////////////////        .searchable(text: $localSearch, prompt: "Filter \(platformTitle.lowercased()) test cases...")
//////////////////    }
//////////////////}
//////////////////
//////////////////
//////////////////
//////////////////
////////////////////import SwiftUI
////////////////////
////////////////////struct CategoryBrowserView: View {
////////////////////    let platformTitle: String
////////////////////    @ObservedObject var viewModel: BreakItViewModel
////////////////////    @State private var localSearch: String = ""
////////////////////
////////////////////    var body: some View {
////////////////////        let items = viewModel.cases(forPlatform: platformTitle, localSearch: localSearch)
////////////////////        let grouped = Dictionary(grouping: items) { $0.domain }
////////////////////        let sortedDomains = grouped.keys.sorted()
////////////////////
////////////////////        VStack(spacing: 0) {
////////////////////            if items.isEmpty {
////////////////////                ContentUnavailableView(
////////////////////                    "No \(platformTitle) Test Cases",
////////////////////                    systemImage: "magnifyingglass",
////////////////////                    description: Text("Try adjusting your search filter.")
////////////////////                )
////////////////////            } else {
////////////////////                ScrollView {
////////////////////                    LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
////////////////////                        ForEach(sortedDomains, id: \.self) { domainKey in
////////////////////                            let domainItems = grouped[domainKey] ?? []
////////////////////                            let sectionKey = "\(platformTitle)_\(domainKey)"
////////////////////                            let isCollapsed = viewModel.collapsedSections.contains(sectionKey)
////////////////////
////////////////////                            Section {
////////////////////                                if !isCollapsed {
////////////////////                                    ForEach(domainItems) { item in
////////////////////                                        NavigationLink(
////////////////////                                            destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////////////////                                        ) {
////////////////////                                            TestHeuristicRowView(item: item, showPlatformBadge: false)
////////////////////                                        }
////////////////////                                        .buttonStyle(.plain)
////////////////////                                    }
////////////////////                                }
////////////////////                            } header: {
////////////////////                                Button {
////////////////////                                    withAnimation(.snappy(duration: 0.2)) {
////////////////////                                        viewModel.toggleSection(sectionKey)
////////////////////                                    }
////////////////////                                } label: {
////////////////////                                    HStack(spacing: 8) {
////////////////////                                        Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
////////////////////                                            .font(.caption.bold())
////////////////////                                            .foregroundStyle(.secondary)
////////////////////                                        Text(domainKey)
////////////////////                                            .font(.subheadline.bold())
////////////////////                                            .foregroundStyle(.primary)
////////////////////                                        Spacer()
////////////////////                                        Text("\(domainItems.count)")
////////////////////                                            .font(.caption2.monospacedDigit().weight(.semibold))
////////////////////                                            .foregroundStyle(.secondary)
////////////////////                                            .padding(.horizontal, 8)
////////////////////                                            .padding(.vertical, 3)
////////////////////                                            .background(Color(.tertiarySystemFill))
////////////////////                                            .clipShape(Capsule())
////////////////////                                    }
////////////////////                                    .padding(.horizontal, 12)
////////////////////                                    .padding(.vertical, 10)
////////////////////                                    .background(.regularMaterial)
////////////////////                                    .clipShape(RoundedRectangle(cornerRadius: 10))
////////////////////                                }
////////////////////                                .buttonStyle(.plain)
////////////////////                            }
////////////////////                        }
////////////////////                    }
////////////////////                    .padding()
////////////////////                    .padding(.bottom, 76)
////////////////////                }
////////////////////            }
////////////////////        }
////////////////////        .background(Color(.systemGroupedBackground))
////////////////////        .navigationTitle("\(platformTitle) Test Cases")
////////////////////        .navigationBarTitleDisplayMode(.inline)
////////////////////        .searchable(text: $localSearch, prompt: "Search \(platformTitle.lowercased()) test cases...")
////////////////////    }
////////////////////}
////////////////////
//////////////////////import SwiftUI
//////////////////////
//////////////////////struct CategoryBrowserView: View {
//////////////////////    let category: String?
//////////////////////    @ObservedObject var viewModel: BreakItViewModel
//////////////////////    @State private var localSearch: String = ""
//////////////////////    
//////////////////////    private var isMasterList: Bool {
//////////////////////        category == nil || category == "ALL_CASES"
//////////////////////    }
//////////////////////    
//////////////////////    var body: some View {
//////////////////////        let items = viewModel.filteredCases(for: category, localSearch: localSearch)
//////////////////////        let grouped = Dictionary(grouping: items) { item in
//////////////////////            isMasterList ? item.domain : item.tier
//////////////////////        }
//////////////////////        let sortedKeys = grouped.keys.sorted()
//////////////////////        
//////////////////////        VStack(spacing: 0) {
//////////////////////            if items.isEmpty {
//////////////////////                ContentUnavailableView.search(text: localSearch)
//////////////////////                    .frame(maxHeight: .infinity)
//////////////////////            } else {
//////////////////////                ScrollView {
//////////////////////                    LazyVStack(spacing: 12, pinnedViews: [.sectionHeaders]) {
//////////////////////                        ForEach(sortedKeys, id: \.self) { sectionKey in
//////////////////////                            let sectionItems = grouped[sectionKey] ?? []
//////////////////////                            let compositeKey = "\(category ?? "ALL")_\(sectionKey)"
//////////////////////                            let isCollapsed = viewModel.collapsedSections.contains(compositeKey)
//////////////////////                            
//////////////////////                            Section {
//////////////////////                                if !isCollapsed {
//////////////////////                                    ForEach(sectionItems) { heuristic in
//////////////////////                                        NavigationLink(destination: TestHeuristicDetailView(heuristic: heuristic)) {
//////////////////////                                            TestHeuristicRowView(item: heuristic, showCategoryBadge: isMasterList)
//////////////////////                                        }
//////////////////////                                        .buttonStyle(.plain)
//////////////////////                                    }
//////////////////////                                }
//////////////////////                            } header: {
//////////////////////                                sectionHeader(
//////////////////////                                    title: sectionKey,
//////////////////////                                    count: sectionItems.count,
//////////////////////                                    isCollapsed: isCollapsed
//////////////////////                                ) {
//////////////////////                                    withAnimation(.snappy(duration: 0.2)) {
//////////////////////                                        viewModel.toggleSection(compositeKey)
//////////////////////                                    }
//////////////////////                                }
//////////////////////                            }
//////////////////////                            .id(sectionKey)
//////////////////////                        }
//////////////////////                    }
//////////////////////                    .padding()
//////////////////////                }
//////////////////////            }
//////////////////////        }
//////////////////////        .background(Color(.systemGroupedBackground))
//////////////////////        .navigationTitle(isMasterList ? "All Test Cases" : (category ?? ""))
//////////////////////        .navigationBarTitleDisplayMode(.inline)
//////////////////////        .searchable(text: $localSearch, prompt: "Filter heuristics...")
//////////////////////    }
//////////////////////    
//////////////////////    private func sectionHeader(
//////////////////////        title: String,
//////////////////////        count: Int,
//////////////////////        isCollapsed: Bool,
//////////////////////        onToggle: @escaping () -> Void
//////////////////////    ) -> some View {
//////////////////////        Button(action: onToggle) {
//////////////////////            HStack(spacing: 8) {
//////////////////////                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
//////////////////////                    .font(.caption.bold())
//////////////////////                    .foregroundStyle(.secondary)
//////////////////////                    .frame(width: 14)
//////////////////////                
//////////////////////                Text(title)
//////////////////////                    .font(.subheadline.bold())
//////////////////////                    .foregroundStyle(.primary)
//////////////////////                
//////////////////////                Spacer()
//////////////////////                
//////////////////////                Text("\(count)")
//////////////////////                    .font(.caption2.monospacedDigit().weight(.semibold))
//////////////////////                    .foregroundStyle(.secondary)
//////////////////////                    .padding(.horizontal, 8)
//////////////////////                    .padding(.vertical, 3)
//////////////////////                    .background(Color(.tertiarySystemFill))
//////////////////////                    .clipShape(Capsule())
//////////////////////            }
//////////////////////            .padding(.horizontal, 12)
//////////////////////            .padding(.vertical, 10)
//////////////////////            .background(.regularMaterial)
//////////////////////            .clipShape(RoundedRectangle(cornerRadius: 10))
//////////////////////        }
//////////////////////        .buttonStyle(.plain)
//////////////////////    }
//////////////////////}
