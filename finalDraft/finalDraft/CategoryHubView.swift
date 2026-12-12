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
