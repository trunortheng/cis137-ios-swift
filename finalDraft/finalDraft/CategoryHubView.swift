import SwiftUI

struct CategoryHubView: View {
    @ObservedObject var viewModel: BreakItViewModel
    var onSelectTab: (HomeTab) -> Void

    var body: some View {
        ZStack(alignment: .top) {
            backgroundLayer

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 10) {
                        Image("homelogo")
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 118)
                            .shadow(color: .purple.opacity(0.40), radius: 16, y: 6)

                        Text("Your testing companion for release readiness.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.78))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 24)

                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.75))

                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
                            .foregroundStyle(.white)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()

                        if !viewModel.searchQuery.isEmpty {
                            Button {
                                viewModel.searchQuery = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 15)
                    .background(Color.white.opacity(0.10))
                    .overlay {
                        Capsule()
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    }
                    .clipShape(Capsule())
                    .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(QuickChipFilter.allCases) { chip in
                                let selected = viewModel.selectedQuickChip == chip
                                Button {
                                    viewModel.selectedQuickChip = chip
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: chipIcon(chip))
                                            .font(.caption.weight(.semibold))
                                        Text(chip.rawValue)
                                            .font(.subheadline.weight(.medium))
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
                                    .foregroundStyle(.white)
                                    .overlay {
                                        Capsule()
                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
                                    }
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }

                    HStack(spacing: 12) {
                        platformCard(
                            title: "Mobile",
                            count: viewModel.mobileCases.count,
                            icon: "iphone",
                            tint: .purple
                        ) {
                            onSelectTab(.mobile)
                        }

                        platformCard(
                            title: "Web",
                            count: viewModel.webCases.count,
                            icon: "laptopcomputer",
                            tint: .cyan
                        ) {
                            onSelectTab(.web)
                        }
                    }
                    .padding(.horizontal)

                    let matches = viewModel.searchMatches
                    if !matches.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Matching Test Cases")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                Spacer()
                                Text("\(matches.count)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            .padding(.horizontal)

                            ForEach(matches.prefix(50)) { item in
                                NavigationLink(
                                    destination: TestHeuristicDetailView(
                                        heuristic: item,
                                        viewModel: viewModel,
                                        siblings: matches
                                    )
                                ) {
                                    TestHeuristicRowView(item: item)
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal)
                            }
                        }
                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        ContentUnavailableView.search(text: viewModel.searchQuery)
                            .foregroundStyle(.white)
                            .padding(.top, 20)
                    }
                }
                .padding(.bottom, 105)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var backgroundLayer: some View {
        GeometryReader { proxy in
            Image("background")
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: [
                            Color.black.opacity(0.20),
                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
        }
        .ignoresSafeArea()
    }

    private func platformCard(
        title: String,
        count: Int,
        icon: String,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Circle()
                    .fill(tint.opacity(0.22))
                    .frame(width: 44, height: 44)
                    .overlay {
                        Image(systemName: icon)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(tint)
                    }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("\(count) test cases")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.68))
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(tint.opacity(0.35), lineWidth: 1)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func chipIcon(_ chip: QuickChipFilter) -> String {
        switch chip {
        case .all: return "sparkles"
        case .criticalHigh: return "flame.fill"
        case .edgeCase: return "square.3.layers.3d"
        case .completed: return "checkmark.circle"
        case .saved: return "bookmark.fill"
        }
    }
}




//import SwiftUI
//
//struct CategoryHubView: View {
//    @ObservedObject var viewModel: BreakItViewModel
//    var onSelectTab: (HomeTab) -> Void
//
//    var body: some View {
//        ZStack(alignment: .top) {
//            backgroundLayer
//
//            ScrollView {
//                VStack(spacing: 20) {
//                    // Prominent Top Home Logo + Tagline
//                    VStack(spacing: 10) {
//                        Image("homelogo")
//                            .resizable()
//                            .scaledToFit()
//                            .frame(maxHeight: 118)
//                            .shadow(color: .purple.opacity(0.40), radius: 16, y: 6)
//
//                        Text("Your testing companion for release readiness.")
//                            .font(.subheadline)
//                            .foregroundStyle(.white.opacity(0.78))
//                            .multilineTextAlignment(.center)
//                    }
//                    .padding(.top, 24)
//
//                    // Pill Search Bar
//                    HStack(spacing: 10) {
//                        Image(systemName: "magnifyingglass")
//                            .font(.body.weight(.semibold))
//                            .foregroundStyle(.white.opacity(0.75))
//
//                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
//                            .foregroundStyle(.white)
//                            .textInputAutocapitalization(.never)
//                            .autocorrectionDisabled()
//
//                        if !viewModel.searchQuery.isEmpty {
//                            Button {
//                                viewModel.searchQuery = ""
//                            } label: {
//                                Image(systemName: "xmark.circle.fill")
//                                    .foregroundStyle(.white.opacity(0.7))
//                            }
//                        }
//                    }
//                    .padding(.horizontal, 18)
//                    .padding(.vertical, 15)
//                    .background(Color.white.opacity(0.10))
//                    .overlay {
//                        Capsule()
//                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
//                    }
//                    .clipShape(Capsule())
//                    .padding(.horizontal)
//
//                    // Quick Filter Chips Row
//                    ScrollView(.horizontal, showsIndicators: false) {
//                        HStack(spacing: 10) {
//                            ForEach(QuickChipFilter.allCases) { chip in
//                                let selected = viewModel.selectedQuickChip == chip
//                                Button {
//                                    viewModel.selectedQuickChip = chip
//                                } label: {
//                                    HStack(spacing: 6) {
//                                        Image(systemName: chipIcon(chip))
//                                            .font(.caption.weight(.semibold))
//                                        Text(chip.rawValue)
//                                            .font(.subheadline.weight(.medium))
//                                    }
//                                    .padding(.horizontal, 14)
//                                    .padding(.vertical, 9)
//                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
//                                    .foregroundStyle(.white)
//                                    .overlay {
//                                        Capsule()
//                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
//                                    }
//                                    .clipShape(Capsule())
//                                }
//                                .buttonStyle(.plain)
//                            }
//                        }
//                        .padding(.horizontal)
//                    }
//
//                    // Two-Column Platform Cards (Mobile & Web)
//                    HStack(spacing: 12) {
//                        platformCard(
//                            title: "Mobile",
//                            count: viewModel.mobileCases.count,
//                            icon: "iphone",
//                            tint: .purple
//                        ) {
//                            onSelectTab(.mobile)
//                        }
//
//                        platformCard(
//                            title: "Web",
//                            count: viewModel.webCases.count,
//                            icon: "laptopcomputer",
//                            tint: .cyan
//                        ) {
//                            onSelectTab(.web)
//                        }
//                    }
//                    .padding(.horizontal)
//
//                    // Live Search / Filter Matches
//                    let matches = viewModel.searchMatches
//                    if !matches.isEmpty {
//                        VStack(alignment: .leading, spacing: 10) {
//                            HStack {
//                                Text("Matching Test Cases")
//                                    .font(.headline)
//                                    .foregroundStyle(.white)
//                                Spacer()
//                                Text("\(matches.count)")
//                                    .font(.caption.monospacedDigit())
//                                    .foregroundStyle(.white.opacity(0.7))
//                            }
//                            .padding(.horizontal)
//
//                            ForEach(matches.prefix(50)) { item in
//                                NavigationLink(
//                                    destination: TestHeuristicDetailView(
//                                        heuristic: item,
//                                        viewModel: viewModel,
//                                        siblings: matches
//                                    )
//                                ) {
//                                    TestHeuristicRowView(item: item)
//                                }
//                                .buttonStyle(.plain)
//                                .padding(.horizontal)
//                            }
//                        }
//                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//                        ContentUnavailableView.search(text: viewModel.searchQuery)
//                            .foregroundStyle(.white)
//                            .padding(.top, 20)
//                    }
//                }
//                .padding(.bottom, 105)
//            }
//        }
//        .preferredColorScheme(.dark)
//    }
//
//    private var backgroundLayer: some View {
//        GeometryReader { proxy in
//            Image("background")
//                .resizable()
//                .scaledToFill()
//                .frame(width: proxy.size.width, height: proxy.size.height)
//                .clipped()
//                .overlay {
//                    LinearGradient(
//                        colors: [
//                            Color.black.opacity(0.20),
//                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
//                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
//                        ],
//                        startPoint: .top,
//                        endPoint: .bottom
//                    )
//                }
//        }
//        .ignoresSafeArea()
//    }
//
//    private func platformCard(
//        title: String,
//        count: Int,
//        icon: String,
//        tint: Color,
//        action: @escaping () -> Void
//    ) -> some View {
//        Button(action: action) {
//            HStack(spacing: 12) {
//                Circle()
//                    .fill(tint.opacity(0.22))
//                    .frame(width: 44, height: 44)
//                    .overlay {
//                        Image(systemName: icon)
//                            .font(.body.weight(.semibold))
//                            .foregroundStyle(tint)
//                    }
//
//                VStack(alignment: .leading, spacing: 3) {
//                    Text(title)
//                        .font(.headline)
//                        .foregroundStyle(.white)
//                    Text("\(count) test cases")
//                        .font(.caption)
//                        .foregroundStyle(.white.opacity(0.68))
//                }
//
//                Spacer(minLength: 4)
//
//                Image(systemName: "chevron.right")
//                    .font(.caption.weight(.semibold))
//                    .foregroundStyle(.white.opacity(0.55))
//            }
//            .padding(14)
//            .frame(maxWidth: .infinity, alignment: .leading)
//            .background(
//                LinearGradient(
//                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
//                    startPoint: .topLeading,
//                    endPoint: .bottomTrailing
//                )
//            )
//            .overlay {
//                RoundedRectangle(cornerRadius: 18, style: .continuous)
//                    .stroke(tint.opacity(0.35), lineWidth: 1)
//            }
//            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
//        }
//        .buttonStyle(.plain)
//    }
//
//    private func chipIcon(_ chip: QuickChipFilter) -> String {
//        switch chip {
//        case .all: return "sparkles"
//        case .criticalHigh: return "flame.fill"
//        case .edgeCase: return "square.3.layers.3d"
//        case .completed: return "checkmark.circle"
//        case .saved: return "bookmark.fill"
//        }
//    }
//}
//
//
//
//
////import SwiftUI
////
////struct CategoryHubView: View {
////    @ObservedObject var viewModel: BreakItViewModel
////    var onSelectTab: (HomeTab) -> Void
////    var onOpenInfo: () -> Void
////
////    private var versionString: String {
////        let ver = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
////        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
////        return "v\(ver) (\(build))"
////    }
////
////    var body: some View {
////        ZStack(alignment: .top) {
////            backgroundLayer
////
////            ScrollView {
////                VStack(spacing: 18) {
////                    // Top Utility Row (Icon-only Info trigger)
////                    HStack {
////                        Spacer()
////                        Button(action: onOpenInfo) {
////                            Image(systemName: "info.circle")
////                                .font(.title3.weight(.semibold))
////                                .foregroundStyle(.white.opacity(0.9))
////                                .frame(width: 36, height: 36)
////                                .background(Color.white.opacity(0.10))
////                                .overlay {
////                                    Circle()
////                                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
////                                }
////                                .clipShape(Circle())
////                        }
////                        .buttonStyle(.plain)
////                        .accessibilityLabel("App Info and FAQ")
////                    }
////                    .padding(.horizontal)
////                    .padding(.top, 8)
////
////                    // Top Home Logo + Tagline
////                    VStack(spacing: 8) {
////                        Image("homelogo")
////                            .resizable()
////                            .scaledToFit()
////                            .frame(maxHeight: 84)
////                            .shadow(color: .purple.opacity(0.35), radius: 12, y: 4)
////
////                        Text("Your testing companion for release readiness.")
////                            .font(.subheadline)
////                            .foregroundStyle(.white.opacity(0.78))
////                            .multilineTextAlignment(.center)
////                    }
////
////                    // Pill Search Bar
////                    HStack(spacing: 10) {
////                        Image(systemName: "magnifyingglass")
////                            .font(.body.weight(.semibold))
////                            .foregroundStyle(.white.opacity(0.75))
////
////                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
////                            .foregroundStyle(.white)
////                            .textInputAutocapitalization(.never)
////                            .autocorrectionDisabled()
////
////                        if !viewModel.searchQuery.isEmpty {
////                            Button {
////                                viewModel.searchQuery = ""
////                            } label: {
////                                Image(systemName: "xmark.circle.fill")
////                                    .foregroundStyle(.white.opacity(0.7))
////                            }
////                        }
////                    }
////                    .padding(.horizontal, 18)
////                    .padding(.vertical, 15)
////                    .background(Color.white.opacity(0.10))
////                    .overlay {
////                        Capsule()
////                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
////                    }
////                    .clipShape(Capsule())
////                    .padding(.horizontal)
////
////                    // Quick Filter Chips Row
////                    ScrollView(.horizontal, showsIndicators: false) {
////                        HStack(spacing: 10) {
////                            ForEach(QuickChipFilter.allCases) { chip in
////                                let selected = viewModel.selectedQuickChip == chip
////                                Button {
////                                    viewModel.selectedQuickChip = chip
////                                } label: {
////                                    HStack(spacing: 6) {
////                                        Image(systemName: chipIcon(chip))
////                                            .font(.caption.weight(.semibold))
////                                        Text(chip.rawValue)
////                                            .font(.subheadline.weight(.medium))
////                                    }
////                                    .padding(.horizontal, 14)
////                                    .padding(.vertical, 9)
////                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
////                                    .foregroundStyle(.white)
////                                    .overlay {
////                                        Capsule()
////                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
////                                    }
////                                    .clipShape(Capsule())
////                                }
////                                .buttonStyle(.plain)
////                            }
////                        }
////                        .padding(.horizontal)
////                    }
////
////                    // Two-Column Platform Cards (Mobile & Web)
////                    HStack(spacing: 12) {
////                        platformCard(
////                            title: "Mobile",
////                            count: viewModel.mobileCases.count,
////                            icon: "iphone",
////                            tint: .purple
////                        ) {
////                            onSelectTab(.mobile)
////                        }
////
////                        platformCard(
////                            title: "Web",
////                            count: viewModel.webCases.count,
////                            icon: "laptopcomputer",
////                            tint: .cyan
////                        ) {
////                            onSelectTab(.web)
////                        }
////                    }
////                    .padding(.horizontal)
////
////                    // Live Search / Filter Matches
////                    let matches = viewModel.searchMatches
////                    if !matches.isEmpty {
////                        VStack(alignment: .leading, spacing: 10) {
////                            HStack {
////                                Text("Matching Test Cases")
////                                    .font(.headline)
////                                    .foregroundStyle(.white)
////                                Spacer()
////                                Text("\(matches.count)")
////                                    .font(.caption.monospacedDigit())
////                                    .foregroundStyle(.white.opacity(0.7))
////                            }
////                            .padding(.horizontal)
////
////                            ForEach(matches.prefix(50)) { item in
////                                NavigationLink(
////                                    destination: TestHeuristicDetailView(
////                                        heuristic: item,
////                                        viewModel: viewModel,
////                                        siblings: matches
////                                    )
////                                ) {
////                                    TestHeuristicRowView(item: item)
////                                }
////                                .buttonStyle(.plain)
////                                .padding(.horizontal)
////                            }
////                        }
////                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
////                        ContentUnavailableView.search(text: viewModel.searchQuery)
////                            .foregroundStyle(.white)
////                            .padding(.top, 20)
////                    } else {
////                        // Subtle App Version & FAQ pill when idle on Home
////                        Button(action: onOpenInfo) {
////                            Text("Break It! \(versionString) • Tap for FAQ & Release Report")
////                                .font(.caption2)
////                                .foregroundStyle(.white.opacity(0.5))
////                                .padding(.top, 8)
////                        }
////                        .buttonStyle(.plain)
////                    }
////                }
////                .padding(.bottom, 105)
////            }
////        }
////        .preferredColorScheme(.dark)
////    }
////
////    private var backgroundLayer: some View {
////        GeometryReader { proxy in
////            Image("background")
////                .resizable()
////                .scaledToFill()
////                .frame(width: proxy.size.width, height: proxy.size.height)
////                .clipped()
////                .overlay {
////                    LinearGradient(
////                        colors: [
////                            Color.black.opacity(0.20),
////                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
////                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
////                        ],
////                        startPoint: .top,
////                        endPoint: .bottom
////                    )
////                }
////        }
////        .ignoresSafeArea()
////    }
////
////    private func platformCard(
////        title: String,
////        count: Int,
////        icon: String,
////        tint: Color,
////        action: @escaping () -> Void
////    ) -> some View {
////        Button(action: action) {
////            HStack(spacing: 12) {
////                Circle()
////                    .fill(tint.opacity(0.22))
////                    .frame(width: 44, height: 44)
////                    .overlay {
////                        Image(systemName: icon)
////                            .font(.body.weight(.semibold))
////                            .foregroundStyle(tint)
////                    }
////
////                VStack(alignment: .leading, spacing: 3) {
////                    Text(title)
////                        .font(.headline)
////                        .foregroundStyle(.white)
////                    Text("\(count) test cases")
////                        .font(.caption)
////                        .foregroundStyle(.white.opacity(0.68))
////                }
////
////                Spacer(minLength: 4)
////
////                Image(systemName: "chevron.right")
////                    .font(.caption.weight(.semibold))
////                    .foregroundStyle(.white.opacity(0.55))
////            }
////            .padding(14)
////            .frame(maxWidth: .infinity, alignment: .leading)
////            .background(
////                LinearGradient(
////                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
////                    startPoint: .topLeading,
////                    endPoint: .bottomTrailing
////                )
////            )
////            .overlay {
////                RoundedRectangle(cornerRadius: 18, style: .continuous)
////                    .stroke(tint.opacity(0.35), lineWidth: 1)
////            }
////            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
////        }
////        .buttonStyle(.plain)
////    }
////
////    private func chipIcon(_ chip: QuickChipFilter) -> String {
////        switch chip {
////        case .all: return "sparkles"
////        case .criticalHigh: return "flame.fill"
////        case .edgeCase: return "square.3.layers.3d"
////        case .completed: return "checkmark.circle"
////        case .saved: return "bookmark.fill"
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
//////struct CategoryHubView: View {
//////    @ObservedObject var viewModel: BreakItViewModel
//////    var onSelectTab: (HomeTab) -> Void
//////    var onOpenInfo: () -> Void
//////
//////    private var versionString: String {
//////        let ver = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
//////        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
//////        return "v\(ver) (\(build))"
//////    }
//////
//////    var body: some View {
//////        ZStack(alignment: .top) {
//////            backgroundLayer
//////
//////            ScrollView {
//////                VStack(spacing: 18) {
//////                    // Top Utility Row (Info / FAQ / Version trigger)
//////                    HStack {
//////                        Spacer()
//////                        Button(action: onOpenInfo) {
//////                            HStack(spacing: 5) {
//////                                Image(systemName: "info.circle")
//////                                    .font(.subheadline.weight(.semibold))
//////                                Text("FAQ & Info")
//////                                    .font(.caption.weight(.semibold))
//////                            }
//////                            .padding(.horizontal, 12)
//////                            .padding(.vertical, 7)
//////                            .background(Color.white.opacity(0.10))
//////                            .foregroundStyle(.white.opacity(0.9))
//////                            .overlay {
//////                                Capsule()
//////                                    .stroke(Color.white.opacity(0.16), lineWidth: 1)
//////                            }
//////                            .clipShape(Capsule())
//////                        }
//////                        .buttonStyle(.plain)
//////                    }
//////                    .padding(.horizontal)
//////                    .padding(.top, 8)
//////
//////                    // Top Home Logo + Tagline
//////                    VStack(spacing: 8) {
//////                        Image("homelogo")
//////                            .resizable()
//////                            .scaledToFit()
//////                            .frame(maxHeight: 84)
//////                            .shadow(color: .purple.opacity(0.35), radius: 12, y: 4)
//////
//////                        Text("Your testing companion for release readiness.")
//////                            .font(.subheadline)
//////                            .foregroundStyle(.white.opacity(0.78))
//////                            .multilineTextAlignment(.center)
//////                    }
//////
//////                    // Pill Search Bar
//////                    HStack(spacing: 10) {
//////                        Image(systemName: "magnifyingglass")
//////                            .font(.body.weight(.semibold))
//////                            .foregroundStyle(.white.opacity(0.75))
//////
//////                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
//////                            .foregroundStyle(.white)
//////                            .textInputAutocapitalization(.never)
//////                            .autocorrectionDisabled()
//////
//////                        if !viewModel.searchQuery.isEmpty {
//////                            Button {
//////                                viewModel.searchQuery = ""
//////                            } label: {
//////                                Image(systemName: "xmark.circle.fill")
//////                                    .foregroundStyle(.white.opacity(0.7))
//////                            }
//////                        }
//////                    }
//////                    .padding(.horizontal, 18)
//////                    .padding(.vertical, 15)
//////                    .background(Color.white.opacity(0.10))
//////                    .overlay {
//////                        Capsule()
//////                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
//////                    }
//////                    .clipShape(Capsule())
//////                    .padding(.horizontal)
//////
//////                    // Quick Filter Chips Row
//////                    ScrollView(.horizontal, showsIndicators: false) {
//////                        HStack(spacing: 10) {
//////                            ForEach(QuickChipFilter.allCases) { chip in
//////                                let selected = viewModel.selectedQuickChip == chip
//////                                Button {
//////                                    viewModel.selectedQuickChip = chip
//////                                } label: {
//////                                    HStack(spacing: 6) {
//////                                        Image(systemName: chipIcon(chip))
//////                                            .font(.caption.weight(.semibold))
//////                                        Text(chip.rawValue)
//////                                            .font(.subheadline.weight(.medium))
//////                                    }
//////                                    .padding(.horizontal, 14)
//////                                    .padding(.vertical, 9)
//////                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
//////                                    .foregroundStyle(.white)
//////                                    .overlay {
//////                                        Capsule()
//////                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
//////                                    }
//////                                    .clipShape(Capsule())
//////                                }
//////                                .buttonStyle(.plain)
//////                            }
//////                        }
//////                        .padding(.horizontal)
//////                    }
//////
//////                    // Two-Column Platform Cards (Mobile & Web)
//////                    HStack(spacing: 12) {
//////                        platformCard(
//////                            title: "Mobile",
//////                            count: viewModel.mobileCases.count,
//////                            icon: "iphone",
//////                            tint: .purple
//////                        ) {
//////                            onSelectTab(.mobile)
//////                        }
//////
//////                        platformCard(
//////                            title: "Web",
//////                            count: viewModel.webCases.count,
//////                            icon: "laptopcomputer",
//////                            tint: .cyan
//////                        ) {
//////                            onSelectTab(.web)
//////                        }
//////                    }
//////                    .padding(.horizontal)
//////
//////                    // Live Search / Filter Matches
//////                    let matches = viewModel.searchMatches
//////                    if !matches.isEmpty {
//////                        VStack(alignment: .leading, spacing: 10) {
//////                            HStack {
//////                                Text("Matching Test Cases")
//////                                    .font(.headline)
//////                                    .foregroundStyle(.white)
//////                                Spacer()
//////                                Text("\(matches.count)")
//////                                    .font(.caption.monospacedDigit())
//////                                    .foregroundStyle(.white.opacity(0.7))
//////                            }
//////                            .padding(.horizontal)
//////
//////                            ForEach(matches.prefix(50)) { item in
//////                                NavigationLink(
//////                                    destination: TestHeuristicDetailView(
//////                                        heuristic: item,
//////                                        viewModel: viewModel,
//////                                        siblings: matches
//////                                    )
//////                                ) {
//////                                    TestHeuristicRowView(item: item)
//////                                }
//////                                .buttonStyle(.plain)
//////                                .padding(.horizontal)
//////                            }
//////                        }
//////                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//////                        ContentUnavailableView.search(text: viewModel.searchQuery)
//////                            .foregroundStyle(.white)
//////                            .padding(.top, 20)
//////                    } else {
//////                        // Subtle App Version & FAQ pill when idle on Home
//////                        Button(action: onOpenInfo) {
//////                            Text("Break It! \(versionString) • Tap for FAQ & Release Report")
//////                                .font(.caption2)
//////                                .foregroundStyle(.white.opacity(0.5))
//////                                .padding(.top, 8)
//////                        }
//////                        .buttonStyle(.plain)
//////                    }
//////                }
//////                .padding(.bottom, 105)
//////            }
//////        }
//////        .preferredColorScheme(.dark)
//////    }
//////
//////    private var backgroundLayer: some View {
//////        GeometryReader { proxy in
//////            Image("background")
//////                .resizable()
//////                .scaledToFill()
//////                .frame(width: proxy.size.width, height: proxy.size.height)
//////                .clipped()
//////                .overlay {
//////                    LinearGradient(
//////                        colors: [
//////                            Color.black.opacity(0.20),
//////                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
//////                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
//////                        ],
//////                        startPoint: .top,
//////                        endPoint: .bottom
//////                    )
//////                }
//////        }
//////        .ignoresSafeArea()
//////    }
//////
//////    private func platformCard(
//////        title: String,
//////        count: Int,
//////        icon: String,
//////        tint: Color,
//////        action: @escaping () -> Void
//////    ) -> some View {
//////        Button(action: action) {
//////            HStack(spacing: 12) {
//////                Circle()
//////                    .fill(tint.opacity(0.22))
//////                    .frame(width: 44, height: 44)
//////                    .overlay {
//////                        Image(systemName: icon)
//////                            .font(.body.weight(.semibold))
//////                            .foregroundStyle(tint)
//////                    }
//////
//////                VStack(alignment: .leading, spacing: 3) {
//////                    Text(title)
//////                        .font(.headline)
//////                        .foregroundStyle(.white)
//////                    Text("\(count) test cases")
//////                        .font(.caption)
//////                        .foregroundStyle(.white.opacity(0.68))
//////                }
//////
//////                Spacer(minLength: 4)
//////
//////                Image(systemName: "chevron.right")
//////                    .font(.caption.weight(.semibold))
//////                    .foregroundStyle(.white.opacity(0.55))
//////            }
//////            .padding(14)
//////            .frame(maxWidth: .infinity, alignment: .leading)
//////            .background(
//////                LinearGradient(
//////                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
//////                    startPoint: .topLeading,
//////                    endPoint: .bottomTrailing
//////                )
//////            )
//////            .overlay {
//////                RoundedRectangle(cornerRadius: 18, style: .continuous)
//////                    .stroke(tint.opacity(0.35), lineWidth: 1)
//////            }
//////            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
//////        }
//////        .buttonStyle(.plain)
//////    }
//////
//////    private func chipIcon(_ chip: QuickChipFilter) -> String {
//////        switch chip {
//////        case .all: return "sparkles"
//////        case .criticalHigh: return "flame.fill"
//////        case .edgeCase: return "square.3.layers.3d"
//////        case .completed: return "checkmark.circle"
//////        case .saved: return "bookmark.fill"
//////        }
//////    }
//////}
//////
//////
//////
////////import SwiftUI
////////
////////struct CategoryHubView: View {
////////    @ObservedObject var viewModel: BreakItViewModel
////////    var onSelectTab: (HomeTab) -> Void
////////
////////    var body: some View {
////////        ZStack(alignment: .top) {
////////            backgroundLayer
////////
////////            ScrollView {
////////                VStack(spacing: 18) {
////////                    // Top Home Logo + Tagline
////////                    VStack(spacing: 8) {
////////                        Image("homelogo")
////////                            .resizable()
////////                            .scaledToFit()
////////                            .frame(maxHeight: 150)
////////                            .shadow(color: .purple.opacity(0.35), radius: 12, y: 4)
////////
////////                        Text("Your testing companion for release readiness.")
////////                            .font(.subheadline)
////////                            .foregroundStyle(.white.opacity(0.78))
////////                            .multilineTextAlignment(.center)
////////                    }
////////                    .padding(.top, 18)
////////
////////                    // Pill Search Bar
////////                    HStack(spacing: 10) {
////////                        Image(systemName: "magnifyingglass")
////////                            .font(.body.weight(.semibold))
////////                            .foregroundStyle(.white.opacity(0.75))
////////
////////                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
////////                            .foregroundStyle(.white)
////////                            .textInputAutocapitalization(.never)
////////                            .autocorrectionDisabled()
////////
////////                        if !viewModel.searchQuery.isEmpty {
////////                            Button {
////////                                viewModel.searchQuery = ""
////////                            } label: {
////////                                Image(systemName: "xmark.circle.fill")
////////                                    .foregroundStyle(.white.opacity(0.7))
////////                            }
////////                        }
////////                    }
////////                    .padding(.horizontal, 18)
////////                    .padding(.vertical, 15)
////////                    .background(Color.white.opacity(0.10))
////////                    .overlay {
////////                        Capsule()
////////                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
////////                    }
////////                    .clipShape(Capsule())
////////                    .padding(.horizontal)
////////
////////                    // Quick Filter Chips Row
////////                    ScrollView(.horizontal, showsIndicators: false) {
////////                        HStack(spacing: 10) {
////////                            ForEach(QuickChipFilter.allCases) { chip in
////////                                let selected = viewModel.selectedQuickChip == chip
////////                                Button {
////////                                    viewModel.selectedQuickChip = chip
////////                                } label: {
////////                                    HStack(spacing: 6) {
////////                                        Image(systemName: chipIcon(chip))
////////                                            .font(.caption.weight(.semibold))
////////                                        Text(chip.rawValue)
////////                                            .font(.subheadline.weight(.medium))
////////                                    }
////////                                    .padding(.horizontal, 14)
////////                                    .padding(.vertical, 9)
////////                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
////////                                    .foregroundStyle(.white)
////////                                    .overlay {
////////                                        Capsule()
////////                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
////////                                    }
////////                                    .clipShape(Capsule())
////////                                }
////////                                .buttonStyle(.plain)
////////                            }
////////                        }
////////                        .padding(.horizontal)
////////                    }
////////
////////                    // Two-Column Platform Cards (Mobile & Web)
////////                    HStack(spacing: 12) {
////////                        platformCard(
////////                            title: "Mobile",
////////                            count: viewModel.mobileCases.count,
////////                            icon: "iphone",
////////                            tint: .purple
////////                        ) {
////////                            onSelectTab(.mobile)
////////                        }
////////
////////                        platformCard(
////////                            title: "Web",
////////                            count: viewModel.webCases.count,
////////                            icon: "laptopcomputer",
////////                            tint: .cyan
////////                        ) {
////////                            onSelectTab(.web)
////////                        }
////////                    }
////////                    .padding(.horizontal)
////////
////////                    // Live Search / Filter Matches
////////                    let matches = viewModel.searchMatches
////////                    if !matches.isEmpty {
////////                        VStack(alignment: .leading, spacing: 10) {
////////                            HStack {
////////                                Text("Matching Test Cases")
////////                                    .font(.headline)
////////                                    .foregroundStyle(.white)
////////                                Spacer()
////////                                Text("\(matches.count)")
////////                                    .font(.caption.monospacedDigit())
////////                                    .foregroundStyle(.white.opacity(0.7))
////////                            }
////////                            .padding(.horizontal)
////////
////////                            ForEach(matches.prefix(50)) { item in
////////                                NavigationLink(
////////                                    destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////                                ) {
////////                                    TestHeuristicRowView(item: item)
////////                                }
////////                                .buttonStyle(.plain)
////////                                .padding(.horizontal)
////////                            }
////////                        }
////////                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
////////                        ContentUnavailableView.search(text: viewModel.searchQuery)
////////                            .foregroundStyle(.white)
////////                            .padding(.top, 20)
////////                    }
////////                }
////////                .padding(.bottom, 105)
////////            }
////////        }
////////        .preferredColorScheme(.dark)
////////    }
////////
////////    private var backgroundLayer: some View {
////////        GeometryReader { proxy in
////////            Image("background")
////////                .resizable()
////////                .scaledToFill()
////////                .frame(width: proxy.size.width, height: proxy.size.height)
////////                .clipped()
////////                .overlay {
////////                    LinearGradient(
////////                        colors: [
////////                            Color.black.opacity(0.20),
////////                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
////////                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
////////                        ],
////////                        startPoint: .top,
////////                        endPoint: .bottom
////////                    )
////////                }
////////        }
////////        .ignoresSafeArea()
////////    }
////////
////////    private func platformCard(
////////        title: String,
////////        count: Int,
////////        icon: String,
////////        tint: Color,
////////        action: @escaping () -> Void
////////    ) -> some View {
////////        Button(action: action) {
////////            HStack(spacing: 12) {
////////                Circle()
////////                    .fill(tint.opacity(0.22))
////////                    .frame(width: 44, height: 44)
////////                    .overlay {
////////                        Image(systemName: icon)
////////                            .font(.body.weight(.semibold))
////////                            .foregroundStyle(tint)
////////                    }
////////
////////                VStack(alignment: .leading, spacing: 3) {
////////                    Text(title)
////////                        .font(.headline)
////////                        .foregroundStyle(.white)
////////                    Text("\(count) test cases")
////////                        .font(.caption)
////////                        .foregroundStyle(.white.opacity(0.68))
////////                }
////////
////////                Spacer(minLength: 4)
////////
////////                Image(systemName: "chevron.right")
////////                    .font(.caption.weight(.semibold))
////////                    .foregroundStyle(.white.opacity(0.55))
////////            }
////////            .padding(14)
////////            .frame(maxWidth: .infinity, alignment: .leading)
////////            .background(
////////                LinearGradient(
////////                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
////////                    startPoint: .topLeading,
////////                    endPoint: .bottomTrailing
////////                )
////////            )
////////            .overlay {
////////                RoundedRectangle(cornerRadius: 18, style: .continuous)
////////                    .stroke(tint.opacity(0.35), lineWidth: 1)
////////            }
////////            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
////////        }
////////        .buttonStyle(.plain)
////////    }
////////
////////    private func chipIcon(_ chip: QuickChipFilter) -> String {
////////        switch chip {
////////        case .all: return "sparkles"
////////        case .criticalHigh: return "flame.fill"
////////        case .edgeCase: return "square.3.layers.3d"
////////        case .completed: return "checkmark.circle"
////////        case .saved: return "bookmark.fill"
////////        }
////////    }
////////}
////////
////////
////////
////////
////////
//////////import SwiftUI
//////////
//////////struct CategoryHubView: View {
//////////    @ObservedObject var viewModel: BreakItViewModel
//////////    var onSelectTab: (HomeTab) -> Void
//////////
//////////    var body: some View {
//////////        ZStack(alignment: .top) {
//////////            backgroundLayer
//////////
//////////            ScrollView {
//////////                VStack(spacing: 18) {
//////////                    VStack(spacing: 8) {
//////////                        RoundedRectangle(cornerRadius: 18, style: .continuous)
//////////                            .fill(
//////////                                LinearGradient(
//////////                                    colors: [Color.purple, Color.blue, Color.cyan],
//////////                                    startPoint: .topLeading,
//////////                                    endPoint: .bottomTrailing
//////////                                )
//////////                            )
//////////                            .frame(width: 64, height: 64)
//////////                            .overlay {
//////////                                Image(systemName: "checkmark")
//////////                                    .font(.system(size: 30, weight: .bold))
//////////                                    .foregroundStyle(.white)
//////////                            }
//////////                            .shadow(color: .purple.opacity(0.45), radius: 14, y: 6)
//////////
//////////                        Text("Break It!")
//////////                            .font(.system(size: 36, weight: .bold, design: .rounded))
//////////                            .foregroundStyle(.white)
//////////
//////////                        Text("Your testing companion for release readiness.")
//////////                            .font(.subheadline)
//////////                            .foregroundStyle(.white.opacity(0.78))
//////////                            .multilineTextAlignment(.center)
//////////                    }
//////////                    .padding(.top, 18)
//////////
//////////                    HStack(spacing: 10) {
//////////                        Image(systemName: "magnifyingglass")
//////////                            .font(.body.weight(.semibold))
//////////                            .foregroundStyle(.white.opacity(0.75))
//////////
//////////                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
//////////                            .foregroundStyle(.white)
//////////                            .textInputAutocapitalization(.never)
//////////                            .autocorrectionDisabled()
//////////
//////////                        if !viewModel.searchQuery.isEmpty {
//////////                            Button {
//////////                                viewModel.searchQuery = ""
//////////                            } label: {
//////////                                Image(systemName: "xmark.circle.fill")
//////////                                    .foregroundStyle(.white.opacity(0.7))
//////////                            }
//////////                        }
//////////                    }
//////////                    .padding(.horizontal, 18)
//////////                    .padding(.vertical, 15)
//////////                    .background(Color.white.opacity(0.10))
//////////                    .overlay {
//////////                        Capsule()
//////////                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
//////////                    }
//////////                    .clipShape(Capsule())
//////////                    .padding(.horizontal)
//////////
//////////                    ScrollView(.horizontal, showsIndicators: false) {
//////////                        HStack(spacing: 10) {
//////////                            ForEach(QuickChipFilter.allCases) { chip in
//////////                                let selected = viewModel.selectedQuickChip == chip
//////////                                Button {
//////////                                    viewModel.selectedQuickChip = chip
//////////                                } label: {
//////////                                    HStack(spacing: 6) {
//////////                                        Image(systemName: chipIcon(chip))
//////////                                            .font(.caption.weight(.semibold))
//////////                                        Text(chip.rawValue)
//////////                                            .font(.subheadline.weight(.medium))
//////////                                    }
//////////                                    .padding(.horizontal, 14)
//////////                                    .padding(.vertical, 9)
//////////                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
//////////                                    .foregroundStyle(.white)
//////////                                    .overlay {
//////////                                        Capsule()
//////////                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
//////////                                    }
//////////                                    .clipShape(Capsule())
//////////                                }
//////////                                .buttonStyle(.plain)
//////////                            }
//////////                        }
//////////                        .padding(.horizontal)
//////////                    }
//////////
//////////                    HStack(spacing: 12) {
//////////                        platformCard(
//////////                            title: "Mobile",
//////////                            count: viewModel.mobileCases.count,
//////////                            icon: "iphone",
//////////                            tint: .purple
//////////                        ) {
//////////                            onSelectTab(.mobile)
//////////                        }
//////////
//////////                        platformCard(
//////////                            title: "Web",
//////////                            count: viewModel.webCases.count,
//////////                            icon: "laptopcomputer",
//////////                            tint: .cyan
//////////                        ) {
//////////                            onSelectTab(.web)
//////////                        }
//////////                    }
//////////                    .padding(.horizontal)
//////////
//////////                    let matches = viewModel.searchMatches
//////////                    if !matches.isEmpty {
//////////                        VStack(alignment: .leading, spacing: 10) {
//////////                            HStack {
//////////                                Text("Matching Test Cases")
//////////                                    .font(.headline)
//////////                                    .foregroundStyle(.white)
//////////                                Spacer()
//////////                                Text("\(matches.count)")
//////////                                    .font(.caption.monospacedDigit())
//////////                                    .foregroundStyle(.white.opacity(0.7))
//////////                            }
//////////                            .padding(.horizontal)
//////////
//////////                            ForEach(matches.prefix(50)) { item in
//////////                                NavigationLink(
//////////                                    destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
//////////                                ) {
//////////                                    TestHeuristicRowView(item: item)
//////////                                }
//////////                                .buttonStyle(.plain)
//////////                                .padding(.horizontal)
//////////                            }
//////////                        }
//////////                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//////////                        ContentUnavailableView.search(text: viewModel.searchQuery)
//////////                            .foregroundStyle(.white)
//////////                            .padding(.top, 20)
//////////                    }
//////////                }
//////////                .padding(.bottom, 105)
//////////            }
//////////        }
//////////        .preferredColorScheme(.dark)
//////////    }
//////////
//////////    private var backgroundLayer: some View {
//////////        GeometryReader { proxy in
//////////            Image("background")
//////////                .resizable()
//////////                .scaledToFill()
//////////                .frame(width: proxy.size.width, height: proxy.size.height)
//////////                .clipped()
//////////                .overlay {
//////////                    LinearGradient(
//////////                        colors: [
//////////                            Color.black.opacity(0.20),
//////////                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
//////////                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
//////////                        ],
//////////                        startPoint: .top,
//////////                        endPoint: .bottom
//////////                    )
//////////                }
//////////        }
//////////        .ignoresSafeArea()
//////////    }
//////////
//////////    private func platformCard(
//////////        title: String,
//////////        count: Int,
//////////        icon: String,
//////////        tint: Color,
//////////        action: @escaping () -> Void
//////////    ) -> some View {
//////////        Button(action: action) {
//////////            HStack(spacing: 12) {
//////////                Circle()
//////////                    .fill(tint.opacity(0.22))
//////////                    .frame(width: 44, height: 44)
//////////                    .overlay {
//////////                        Image(systemName: icon)
//////////                            .font(.body.weight(.semibold))
//////////                            .foregroundStyle(tint)
//////////                    }
//////////
//////////                VStack(alignment: .leading, spacing: 3) {
//////////                    Text(title)
//////////                        .font(.headline)
//////////                        .foregroundStyle(.white)
//////////                    Text("\(count) test cases")
//////////                        .font(.caption)
//////////                        .foregroundStyle(.white.opacity(0.68))
//////////                }
//////////
//////////                Spacer(minLength: 4)
//////////
//////////                Image(systemName: "chevron.right")
//////////                    .font(.caption.weight(.semibold))
//////////                    .foregroundStyle(.white.opacity(0.55))
//////////            }
//////////            .padding(14)
//////////            .frame(maxWidth: .infinity, alignment: .leading)
//////////            .background(
//////////                LinearGradient(
//////////                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
//////////                    startPoint: .topLeading,
//////////                    endPoint: .bottomTrailing
//////////                )
//////////            )
//////////            .overlay {
//////////                RoundedRectangle(cornerRadius: 18, style: .continuous)
//////////                    .stroke(tint.opacity(0.35), lineWidth: 1)
//////////            }
//////////            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
//////////        }
//////////        .buttonStyle(.plain)
//////////    }
//////////
//////////    private func chipIcon(_ chip: QuickChipFilter) -> String {
//////////        switch chip {
//////////        case .all: return "sparkles"
//////////        case .criticalHigh: return "flame.fill"
//////////        case .edgeCase: return "square.3.layers.3d"
//////////        case .completed: return "checkmark.circle"
//////////        case .saved: return "bookmark.fill"
//////////        }
//////////    }
//////////}
//////////
//////////
//////////
//////////
////////////import SwiftUI
////////////
////////////struct CategoryHubView: View {
////////////    @ObservedObject var viewModel: BreakItViewModel
////////////    var onSelectTab: (HomeTab) -> Void
////////////
////////////    var body: some View {
////////////        ZStack(alignment: .top) {
////////////            backgroundLayer
////////////
////////////            ScrollView {
////////////                VStack(spacing: 18) {
////////////                    // Top App Badge + Title + Tagline
////////////                    VStack(spacing: 8) {
////////////                        RoundedRectangle(cornerRadius: 18, style: .continuous)
////////////                            .fill(
////////////                                LinearGradient(
////////////                                    colors: [Color.purple, Color.blue, Color.cyan],
////////////                                    startPoint: .topLeading,
////////////                                    endPoint: .bottomTrailing
////////////                                )
////////////                            )
////////////                            .frame(width: 64, height: 64)
////////////                            .overlay {
////////////                                Image(systemName: "checkmark")
////////////                                    .font(.system(size: 30, weight: .bold))
////////////                                    .foregroundStyle(.white)
////////////                            }
////////////                            .shadow(color: .purple.opacity(0.45), radius: 14, y: 6)
////////////
////////////                        Text("Break It!")
////////////                            .font(.system(size: 36, weight: .bold, design: .rounded))
////////////                            .foregroundStyle(.white)
////////////
////////////                        Text("Your testing companion for release readiness.")
////////////                            .font(.subheadline)
////////////                            .foregroundStyle(.white.opacity(0.78))
////////////                            .multilineTextAlignment(.center)
////////////                    }
////////////                    .padding(.top, 18)
////////////
////////////                    // Pill Search Bar
////////////                    HStack(spacing: 10) {
////////////                        Image(systemName: "magnifyingglass")
////////////                            .font(.body.weight(.semibold))
////////////                            .foregroundStyle(.white.opacity(0.75))
////////////
////////////                        TextField("Search test ideas, cases, risks...", text: $viewModel.searchQuery)
////////////                            .foregroundStyle(.white)
////////////                            .textInputAutocapitalization(.never)
////////////                            .autocorrectionDisabled()
////////////
////////////                        if !viewModel.searchQuery.isEmpty {
////////////                            Button {
////////////                                viewModel.searchQuery = ""
////////////                            } label: {
////////////                                Image(systemName: "xmark.circle.fill")
////////////                                    .foregroundStyle(.white.opacity(0.7))
////////////                            }
////////////                        }
////////////                    }
////////////                    .padding(.horizontal, 18)
////////////                    .padding(.vertical, 15)
////////////                    .background(Color.white.opacity(0.10))
////////////                    .overlay {
////////////                        Capsule()
////////////                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
////////////                    }
////////////                    .clipShape(Capsule())
////////////                    .padding(.horizontal)
////////////
////////////                    // Quick Filter Chips Row
////////////                    ScrollView(.horizontal, showsIndicators: false) {
////////////                        HStack(spacing: 10) {
////////////                            ForEach(QuickChipFilter.allCases) { chip in
////////////                                let selected = viewModel.selectedQuickChip == chip
////////////                                Button {
////////////                                    viewModel.selectedQuickChip = chip
////////////                                } label: {
////////////                                    HStack(spacing: 6) {
////////////                                        Image(systemName: chipIcon(chip))
////////////                                            .font(.caption.weight(.semibold))
////////////                                        Text(chip.rawValue)
////////////                                            .font(.subheadline.weight(.medium))
////////////                                    }
////////////                                    .padding(.horizontal, 14)
////////////                                    .padding(.vertical, 9)
////////////                                    .background(selected ? Color.purple : Color.white.opacity(0.08))
////////////                                    .foregroundStyle(.white)
////////////                                    .overlay {
////////////                                        Capsule()
////////////                                            .stroke(selected ? Color.purple.opacity(0.8) : Color.white.opacity(0.14), lineWidth: 1)
////////////                                    }
////////////                                    .clipShape(Capsule())
////////////                                }
////////////                                .buttonStyle(.plain)
////////////                            }
////////////                        }
////////////                        .padding(.horizontal)
////////////                    }
////////////
////////////                    // Two-Column Platform Cards (Mobile & Web)
////////////                    HStack(spacing: 12) {
////////////                        platformCard(
////////////                            title: "Mobile",
////////////                            count: viewModel.mobileCases.count,
////////////                            icon: "iphone",
////////////                            tint: .purple
////////////                        ) {
////////////                            onSelectTab(.mobile)
////////////                        }
////////////
////////////                        platformCard(
////////////                            title: "Web",
////////////                            count: viewModel.webCases.count,
////////////                            icon: "laptopcomputer",
////////////                            tint: .cyan
////////////                        ) {
////////////                            onSelectTab(.web)
////////////                        }
////////////                    }
////////////                    .padding(.horizontal)
////////////
////////////                    // Live Search / Filter Matches
////////////                    let matches = viewModel.searchMatches
////////////                    if !matches.isEmpty {
////////////                        VStack(alignment: .leading, spacing: 10) {
////////////                            HStack {
////////////                                Text("Matching Test Cases")
////////////                                    .font(.headline)
////////////                                    .foregroundStyle(.white)
////////////                                Spacer()
////////////                                Text("\(matches.count)")
////////////                                    .font(.caption.monospacedDigit())
////////////                                    .foregroundStyle(.white.opacity(0.7))
////////////                            }
////////////                            .padding(.horizontal)
////////////
////////////                            ForEach(matches.prefix(50)) { item in
////////////                                NavigationLink(
////////////                                    destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////////                                ) {
////////////                                    TestHeuristicRowView(item: item)
////////////                                }
////////////                                .buttonStyle(.plain)
////////////                                .padding(.horizontal)
////////////                            }
////////////                        }
////////////                    } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
////////////                        ContentUnavailableView.search(text: viewModel.searchQuery)
////////////                            .foregroundStyle(.white)
////////////                            .padding(.top, 20)
////////////                    }
////////////                }
////////////                .padding(.bottom, 105)
////////////            }
////////////        }
////////////        .preferredColorScheme(.dark)
////////////    }
////////////
////////////    private var backgroundLayer: some View {
////////////        GeometryReader { proxy in
////////////            Image("background")
////////////                .resizable()
////////////                .scaledToFill()
////////////                .frame(width: proxy.size.width, height: proxy.size.height)
////////////                .clipped()
////////////                .overlay {
////////////                    LinearGradient(
////////////                        colors: [
////////////                            Color.black.opacity(0.20),
////////////                            Color(red: 0.03, green: 0.04, blue: 0.08).opacity(0.82),
////////////                            Color(red: 0.02, green: 0.03, blue: 0.06).opacity(0.96)
////////////                        ],
////////////                        startPoint: .top,
////////////                        endPoint: .bottom
////////////                    )
////////////                }
////////////        }
////////////        .ignoresSafeArea()
////////////    }
////////////
////////////    private func platformCard(
////////////        title: String,
////////////        count: Int,
////////////        icon: String,
////////////        tint: Color,
////////////        action: @escaping () -> Void
////////////    ) -> some View {
////////////        Button(action: action) {
////////////            HStack(spacing: 12) {
////////////                Circle()
////////////                    .fill(tint.opacity(0.22))
////////////                    .frame(width: 44, height: 44)
////////////                    .overlay {
////////////                        Image(systemName: icon)
////////////                            .font(.body.weight(.semibold))
////////////                            .foregroundStyle(tint)
////////////                    }
////////////
////////////                VStack(alignment: .leading, spacing: 3) {
////////////                    Text(title)
////////////                        .font(.headline)
////////////                        .foregroundStyle(.white)
////////////                    Text("\(count) test cases")
////////////                        .font(.caption)
////////////                        .foregroundStyle(.white.opacity(0.68))
////////////                }
////////////
////////////                Spacer(minLength: 4)
////////////
////////////                Image(systemName: "chevron.right")
////////////                    .font(.caption.weight(.semibold))
////////////                    .foregroundStyle(.white.opacity(0.55))
////////////            }
////////////            .padding(14)
////////////            .frame(maxWidth: .infinity, alignment: .leading)
////////////            .background(
////////////                LinearGradient(
////////////                    colors: [tint.opacity(0.18), Color.white.opacity(0.06)],
////////////                    startPoint: .topLeading,
////////////                    endPoint: .bottomTrailing
////////////                )
////////////            )
////////////            .overlay {
////////////                RoundedRectangle(cornerRadius: 18, style: .continuous)
////////////                    .stroke(tint.opacity(0.35), lineWidth: 1)
////////////            }
////////////            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
////////////        }
////////////        .buttonStyle(.plain)
////////////    }
////////////
////////////    private func chipIcon(_ chip: QuickChipFilter) -> String {
////////////        switch chip {
////////////        case .all: return "sparkles"
////////////        case .criticalHigh: return "flame.fill"
////////////        case .edgeCase: return "square.3.layers.3d"
////////////        case .completed: return "checkmark.circle"
////////////        case .saved: return "bookmark.fill"
////////////        }
////////////    }
////////////}
////////////
////////////
////////////
//////////////import SwiftUI
//////////////
//////////////struct CategoryHubView: View {
//////////////    @ObservedObject var viewModel: BreakItViewModel
//////////////
//////////////    var body: some View {
//////////////        ScrollView {
//////////////            VStack(spacing: 18) {
//////////////                Text("Break It!")
//////////////                    .font(.system(size: 34, weight: .bold, design: .rounded))
//////////////                    .frame(maxWidth: .infinity, alignment: .center)
//////////////                    .padding(.top, 12)
//////////////
//////////////                // Pill Search Bar for Test Cases
//////////////                HStack(spacing: 10) {
//////////////                    Image(systemName: "magnifyingglass")
//////////////                        .font(.body.weight(.semibold))
//////////////                        .foregroundStyle(.secondary)
//////////////
//////////////                    TextField("Search test cases...", text: $viewModel.searchQuery)
//////////////                        .textInputAutocapitalization(.never)
//////////////                        .autocorrectionDisabled()
//////////////
//////////////                    if !viewModel.searchQuery.isEmpty {
//////////////                        Button {
//////////////                            viewModel.searchQuery = ""
//////////////                        } label: {
//////////////                            Image(systemName: "xmark.circle.fill")
//////////////                                .foregroundStyle(.secondary)
//////////////                        }
//////////////                    }
//////////////                }
//////////////                .padding(.horizontal, 16)
//////////////                .padding(.vertical, 14)
//////////////                .background(Color(.secondarySystemGroupedBackground))
//////////////                .clipShape(Capsule())
//////////////                .padding(.horizontal)
//////////////
//////////////                // Quick Filter Chips Row
//////////////                ScrollView(.horizontal, showsIndicators: false) {
//////////////                    HStack(spacing: 10) {
//////////////                        ForEach(QuickChipFilter.allCases) { chip in
//////////////                            let selected = viewModel.selectedQuickChip == chip
//////////////                            Button {
//////////////                                viewModel.selectedQuickChip = chip
//////////////                            } label: {
//////////////                                Text(chip.rawValue)
//////////////                                    .font(.subheadline.weight(.medium))
//////////////                                    .padding(.horizontal, 14)
//////////////                                    .padding(.vertical, 8)
//////////////                                    .background(selected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
//////////////                                    .foregroundStyle(selected ? .white : .primary)
//////////////                                    .clipShape(Capsule())
//////////////                            }
//////////////                            .buttonStyle(.plain)
//////////////                        }
//////////////                    }
//////////////                    .padding(.horizontal)
//////////////                }
//////////////
//////////////                // Million-User Release Readiness Card
//////////////                VStack(alignment: .leading, spacing: 8) {
//////////////                    HStack {
//////////////                        Text("Million-User Release Readiness")
//////////////                            .font(.subheadline.weight(.semibold))
//////////////                        Spacer()
//////////////                        Text("\(viewModel.releaseReadinessPercent)%")
//////////////                            .font(.subheadline.monospacedDigit().bold())
//////////////                            .foregroundStyle(viewModel.releaseReadinessPercent >= 80 ? .green : .orange)
//////////////                    }
//////////////
//////////////                    ProgressView(value: Double(viewModel.releaseReadinessPercent), total: 100)
//////////////                        .tint(viewModel.releaseReadinessPercent >= 80 ? .green : .orange)
//////////////
//////////////                    Text("\(viewModel.openBlockersCount) open high/critical blockers • \(viewModel.savedCases.count) in release run")
//////////////                        .font(.caption)
//////////////                        .foregroundStyle(.secondary)
//////////////                }
//////////////                .padding(14)
//////////////                .background(Color(.secondarySystemGroupedBackground))
//////////////                .clipShape(RoundedRectangle(cornerRadius: 16))
//////////////                .padding(.horizontal)
//////////////
//////////////                // Compact Platform Summary Cards
//////////////                HStack(spacing: 12) {
//////////////                    summaryCard(title: "Mobile", value: "\(viewModel.mobileCases.count)", subtitle: "Test cases")
//////////////                    summaryCard(title: "Web", value: "\(viewModel.webCases.count)", subtitle: "Test cases")
//////////////                }
//////////////                .padding(.horizontal)
//////////////
//////////////                // Live Search / Filtered Test Case Results
//////////////                let matches = viewModel.searchMatches
//////////////                if !matches.isEmpty {
//////////////                    VStack(alignment: .leading, spacing: 10) {
//////////////                        HStack {
//////////////                            Text("Matching Test Cases")
//////////////                                .font(.headline)
//////////////                            Spacer()
//////////////                            Text("\(matches.count)")
//////////////                                .font(.caption.monospacedDigit())
//////////////                                .foregroundStyle(.secondary)
//////////////                        }
//////////////                        .padding(.horizontal)
//////////////
//////////////                        ForEach(matches.prefix(50)) { item in
//////////////                            NavigationLink(
//////////////                                destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
//////////////                            ) {
//////////////                                TestHeuristicRowView(item: item)
//////////////                            }
//////////////                            .buttonStyle(.plain)
//////////////                            .padding(.horizontal)
//////////////                        }
//////////////                    }
//////////////                } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//////////////                    ContentUnavailableView.search(text: viewModel.searchQuery)
//////////////                        .padding(.top, 24)
//////////////                }
//////////////            }
//////////////            .padding(.bottom, 96)
//////////////        }
//////////////        .background(Color(.systemGroupedBackground))
//////////////    }
//////////////
//////////////    private func summaryCard(title: String, value: String, subtitle: String) -> some View {
//////////////        VStack(alignment: .leading, spacing: 6) {
//////////////            Text(title)
//////////////                .font(.caption.weight(.semibold))
//////////////                .foregroundStyle(.secondary)
//////////////            Text(value)
//////////////                .font(.title2.bold().monospacedDigit())
//////////////            Text(subtitle)
//////////////                .font(.caption2)
//////////////                .foregroundStyle(.secondary)
//////////////        }
//////////////        .frame(maxWidth: .infinity, alignment: .leading)
//////////////        .padding(14)
//////////////        .background(Color(.secondarySystemGroupedBackground))
//////////////        .clipShape(RoundedRectangle(cornerRadius: 16))
//////////////    }
//////////////}
//////////////
//////////////
//////////////
//////////////
////////////////import SwiftUI
////////////////
////////////////struct CategoryHubView: View {
////////////////    @ObservedObject var viewModel: BreakItViewModel
////////////////
////////////////    var body: some View {
////////////////        ScrollView {
////////////////            VStack(spacing: 18) {
////////////////                Text("Break It!")
////////////////                    .font(.system(size: 34, weight: .bold, design: .rounded))
////////////////                    .frame(maxWidth: .infinity, alignment: .center)
////////////////                    .padding(.top, 12)
////////////////
////////////////                // Pill Search Bar for Test Cases
////////////////                HStack(spacing: 10) {
////////////////                    Image(systemName: "magnifyingglass")
////////////////                        .font(.body.weight(.semibold))
////////////////                        .foregroundStyle(.secondary)
////////////////
////////////////                    TextField("Search test cases...", text: $viewModel.searchQuery)
////////////////                        .textInputAutocapitalization(.never)
////////////////                        .autocorrectionDisabled()
////////////////
////////////////                    if !viewModel.searchQuery.isEmpty {
////////////////                        Button {
////////////////                            viewModel.searchQuery = ""
////////////////                        } label: {
////////////////                            Image(systemName: "xmark.circle.fill")
////////////////                                .foregroundStyle(.secondary)
////////////////                        }
////////////////                    }
////////////////                }
////////////////                .padding(.horizontal, 16)
////////////////                .padding(.vertical, 14)
////////////////                .background(Color(.secondarySystemGroupedBackground))
////////////////                .clipShape(Capsule())
////////////////                .padding(.horizontal)
////////////////
////////////////                // Quick Filter Chips Row (mirrors action pills under search bar)
////////////////                ScrollView(.horizontal, showsIndicators: false) {
////////////////                    HStack(spacing: 10) {
////////////////                        ForEach(QuickChipFilter.allCases) { chip in
////////////////                            let selected = viewModel.selectedQuickChip == chip
////////////////                            Button {
////////////////                                viewModel.selectedQuickChip = chip
////////////////                            } label: {
////////////////                                Text(chip.rawValue)
////////////////                                    .font(.subheadline.weight(.medium))
////////////////                                    .padding(.horizontal, 14)
////////////////                                    .padding(.vertical, 8)
////////////////                                    .background(selected ? Color.accentColor : Color(.secondarySystemGroupedBackground))
////////////////                                    .foregroundStyle(selected ? .white : .primary)
////////////////                                    .clipShape(Capsule())
////////////////                            }
////////////////                            .buttonStyle(.plain)
////////////////                        }
////////////////                    }
////////////////                    .padding(.horizontal)
////////////////                }
////////////////
////////////////                // Compact Summary Cards (mirrors status row in screenshot)
////////////////                HStack(spacing: 12) {
////////////////                    summaryCard(title: "Mobile", value: "\(viewModel.mobileCases.count)", subtitle: "Test cases")
////////////////                    summaryCard(title: "Web", value: "\(viewModel.webCases.count)", subtitle: "Test cases")
////////////////                }
////////////////                .padding(.horizontal)
////////////////
////////////////                // Live Search / Filtered Test Case Results
////////////////                let matches = viewModel.searchMatches
////////////////                if !matches.isEmpty {
////////////////                    VStack(alignment: .leading, spacing: 10) {
////////////////                        HStack {
////////////////                            Text("Matching Test Cases")
////////////////                                .font(.headline)
////////////////                            Spacer()
////////////////                            Text("\(matches.count)")
////////////////                                .font(.caption.monospacedDigit())
////////////////                                .foregroundStyle(.secondary)
////////////////                        }
////////////////                        .padding(.horizontal)
////////////////
////////////////                        ForEach(matches.prefix(50)) { item in
////////////////                            NavigationLink(
////////////////                                destination: TestHeuristicDetailView(heuristic: item, viewModel: viewModel)
////////////////                            ) {
////////////////                                TestHeuristicRowView(item: item)
////////////////                            }
////////////////                            .buttonStyle(.plain)
////////////////                            .padding(.horizontal)
////////////////                        }
////////////////                    }
////////////////                } else if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
////////////////                    ContentUnavailableView.search(text: viewModel.searchQuery)
////////////////                        .padding(.top, 24)
////////////////                }
////////////////            }
////////////////            .padding(.bottom, 90)
////////////////        }
////////////////        .background(Color(.systemGroupedBackground))
////////////////    }
////////////////
////////////////    private func summaryCard(title: String, value: String, subtitle: String) -> some View {
////////////////        VStack(alignment: .leading, spacing: 6) {
////////////////            Text(title)
////////////////                .font(.caption.weight(.semibold))
////////////////                .foregroundStyle(.secondary)
////////////////            Text(value)
////////////////                .font(.title2.bold().monospacedDigit())
////////////////            Text(subtitle)
////////////////                .font(.caption2)
////////////////                .foregroundStyle(.secondary)
////////////////        }
////////////////        .frame(maxWidth: .infinity, alignment: .leading)
////////////////        .padding(14)
////////////////        .background(Color(.secondarySystemGroupedBackground))
////////////////        .clipShape(RoundedRectangle(cornerRadius: 16))
////////////////    }
////////////////}
////////////////
//////////////////import SwiftUI
//////////////////
//////////////////struct CategoryHubView: View {
//////////////////    @ObservedObject var viewModel: BreakItViewModel
//////////////////    
//////////////////    var body: some View {
//////////////////        NavigationStack {
//////////////////            ScrollView {
//////////////////                VStack(spacing: 20) {
//////////////////                    // Show search results banner/list if user is searching
//////////////////                    if !viewModel.globalSearchResults.isEmpty {
//////////////////                        searchPreviewSection
//////////////////                    }
//////////////////                    
//////////////////                    NavigationLink(destination: CategoryBrowserView(category: "ALL_CASES", viewModel: viewModel)) {
//////////////////                        HStack {
//////////////////                            Image(systemName: "square.grid.2x2.fill")
//////////////////                                .font(.title2)
//////////////////                                .foregroundColor(.white)
//////////////////                            VStack(alignment: .leading, spacing: 4) {
//////////////////                                Text("All Test Cases")
//////////////////                                    .font(.headline)
//////////////////                                    .foregroundColor(.white)
//////////////////                                Text("Browse all \(viewModel.allTestCases.count) heuristics across categories")
//////////////////                                    .font(.subheadline)
//////////////////                                    .foregroundColor(.white.opacity(0.8))
//////////////////                            }
//////////////////                            Spacer()
//////////////////                            Image(systemName: "chevron.right")
//////////////////                                .foregroundColor(.white.opacity(0.8))
//////////////////                        }
//////////////////                        .padding()
//////////////////                        .background(Color.accentColor)
//////////////////                        .cornerRadius(12)
//////////////////                    }
//////////////////                    .padding(.horizontal)
//////////////////                    
//////////////////                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
//////////////////                        ForEach(viewModel.categorySummaries, id: \.category) { summary in
//////////////////                            NavigationLink(destination: CategoryBrowserView(category: summary.category, viewModel: viewModel)) {
//////////////////                                CategoryCardView(
//////////////////                                    category: summary.category,
//////////////////                                    count: summary.count,
//////////////////                                    icon: summary.icon,
//////////////////                                    color: summary.color
//////////////////                                )
//////////////////                            }
//////////////////                        }
//////////////////                    }
//////////////////                    .padding(.horizontal)
//////////////////                }
//////////////////                .padding(.vertical)
//////////////////            }
//////////////////            .navigationTitle("BreakIt Hub")
//////////////////            .searchable(text: $viewModel.searchQuery, prompt: "Search all heuristics...")
//////////////////            .navigationDestination(for: TestHeuristic.self) { heuristic in
//////////////////                TestHeuristicDetailView(heuristic: heuristic)
//////////////////            }
//////////////////        }
//////////////////    }
//////////////////    
//////////////////    private var searchPreviewSection: some View {
//////////////////        VStack(alignment: .leading, spacing: 8) {
//////////////////            Text("Search Results (\(viewModel.globalSearchResults.count))")
//////////////////                .font(.headline)
//////////////////                .padding(.horizontal)
//////////////////            
//////////////////            ScrollView(.horizontal, showsIndicators: false) {
//////////////////                HStack(spacing: 12) {
//////////////////                    ForEach(viewModel.globalSearchResults) { heuristic in
//////////////////                        NavigationLink(destination: TestHeuristicDetailView(heuristic: heuristic)) {
//////////////////                            VStack(alignment: .leading, spacing: 4) {
//////////////////                                Text(heuristic.id)
//////////////////                                    .font(.caption2.monospaced().bold())
//////////////////                                    .padding(.horizontal, 6)
//////////////////                                    .padding(.vertical, 2)
//////////////////                                    .background(Color.accentColor.opacity(0.2))
//////////////////                                    .cornerRadius(4)
//////////////////                                Text(heuristic.title)
//////////////////                                    .font(.subheadline.bold())
//////////////////                                    .lineLimit(1)
//////////////////                                    .foregroundColor(.primary)
//////////////////                                Text(heuristic.domain)
//////////////////                                    .font(.caption)
//////////////////                                    .foregroundColor(.secondary)
//////////////////                            }
//////////////////                            .padding()
//////////////////                            .frame(width: 220, height: 95)
//////////////////                            .background(Color(.secondarySystemGroupedBackground))
//////////////////                            .cornerRadius(10)
//////////////////                        }
//////////////////                        .buttonStyle(.plain)
//////////////////                    }
//////////////////                }
//////////////////                .padding(.horizontal)
//////////////////            }
//////////////////        }
//////////////////    }
//////////////////}
