import SwiftUI

enum HomeTab: String, CaseIterable {
    case search = "Home"
    case mobile = "Mobile"
    case web = "Web"
    case saved = "Run"
}

struct ContentView: View {
    @StateObject private var viewModel = BreakItViewModel()
    @State private var activeTab: HomeTab = .search
    @State private var showSplashScreen: Bool = true
    @State private var showInfoSheet: Bool = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Group {
                    switch activeTab {
                    case .search:
                        CategoryHubView(viewModel: viewModel) { chosenTab in
                            withAnimation(.snappy(duration: 0.2)) {
                                activeTab = chosenTab
                            }
                        }
                    case .mobile:
                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
                    case .web:
                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
                    case .saved:
                        CategoryBrowserView(platformTitle: "Saved", viewModel: viewModel)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                if !showSplashScreen {
                    HStack(spacing: 4) {
                        bottomButton(tab: .search, icon: "house.fill", title: "Home")
                        bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
                        bottomButton(tab: .web, icon: "globe", title: "Web")
                        bottomButton(tab: .saved, icon: "bookmark.fill", title: "Run")

                        Button {
                            showInfoSheet = true
                        } label: {
                            Image(systemName: "info.circle")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.78))
                                .frame(width: 36, height: 36)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("App Info and FAQ")
                    }
                    .padding(6)
                    .background(Color(red: 0.08, green: 0.09, blue: 0.14).opacity(0.92))
                    .overlay {
                        Capsule()
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    }
                    .clipShape(Capsule())
                    .shadow(color: .black.opacity(0.45), radius: 14, y: 6)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .overlay {
                if showSplashScreen {
                    splashScreenOverlay
                        .transition(.opacity)
                        .zIndex(10)
                }
            }
            .sheet(isPresented: $showInfoSheet) {
                AppInfoSheetView(viewModel: viewModel) {
                    triggerSplashReplay()
                }
            }
        }
        .preferredColorScheme(.dark)
        .task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            withAnimation(.easeOut(duration: 0.35)) {
                showSplashScreen = false
            }
        }
    }

    private func triggerSplashReplay() {
        withAnimation(.easeIn(duration: 0.2)) {
            showSplashScreen = true
        }
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            await MainActor.run {
                withAnimation(.easeOut(duration: 0.35)) {
                    showSplashScreen = false
                }
            }
        }
    }

    private var splashScreenOverlay: some View {
        GeometryReader { proxy in
            Image("splashscreen")
                .resizable()
                .scaledToFill()
                .frame(width: proxy.size.width, height: proxy.size.height)
                .clipped()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.25)) {
                        showSplashScreen = false
                    }
                }
        }
        .ignoresSafeArea()
    }

    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
        let isSelected = activeTab == tab
        return Button {
            withAnimation(.snappy(duration: 0.2)) {
                activeTab = tab
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption.weight(.semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(isSelected ? Color.purple.opacity(0.75) : Color.clear)
            .foregroundStyle(isSelected ? .white : .white.opacity(0.72))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}





//import SwiftUI
//
//enum HomeTab: String, CaseIterable {
//    case search = "Home"
//    case mobile = "Mobile"
//    case web = "Web"
//    case saved = "Run"
//}
//
//struct ContentView: View {
//    @StateObject private var viewModel = BreakItViewModel()
//    @State private var activeTab: HomeTab = .search
//    @State private var showSplashScreen: Bool = true
//    @State private var showInfoSheet: Bool = false
//
//    var body: some View {
//        NavigationStack {
//            ZStack(alignment: .bottom) {
//                Group {
//                    switch activeTab {
//                    case .search:
//                        CategoryHubView(viewModel: viewModel) { chosenTab in
//                            withAnimation(.snappy(duration: 0.2)) {
//                                activeTab = chosenTab
//                            }
//                        }
//                    case .mobile:
//                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
//                    case .web:
//                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
//                    case .saved:
//                        CategoryBrowserView(platformTitle: "Saved", viewModel: viewModel)
//                    }
//                }
//                .frame(maxWidth: .infinity, maxHeight: .infinity)
//
//                if !showSplashScreen {
//                    HStack(spacing: 4) {
//                        bottomButton(tab: .search, icon: "house.fill", title: "Home")
//                        bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
//                        bottomButton(tab: .web, icon: "globe", title: "Web")
//                        bottomButton(tab: .saved, icon: "bookmark.fill", title: "Run")
//
//                        Button {
//                            showInfoSheet = true
//                        } label: {
//                            Image(systemName: "info.circle")
//                                .font(.body.weight(.semibold))
//                                .foregroundStyle(.white.opacity(0.78))
//                                .frame(width: 36, height: 36)
//                        }
//                        .buttonStyle(.plain)
//                        .accessibilityLabel("App Info and FAQ")
//                    }
//                    .padding(6)
//                    .background(Color(red: 0.08, green: 0.09, blue: 0.14).opacity(0.92))
//                    .overlay {
//                        Capsule()
//                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
//                    }
//                    .clipShape(Capsule())
//                    .shadow(color: .black.opacity(0.45), radius: 14, y: 6)
//                    .padding(.horizontal, 14)
//                    .padding(.bottom, 10)
//                    .transition(.opacity.combined(with: .move(edge: .bottom)))
//                }
//            }
//            .overlay {
//                if showSplashScreen {
//                    splashScreenOverlay
//                        .transition(.opacity)
//                        .zIndex(10)
//                }
//            }
//            .sheet(isPresented: $showInfoSheet) {
//                AppInfoSheetView(viewModel: viewModel) {
//                    triggerSplashReplay()
//                }
//            }
//        }
//        .preferredColorScheme(.dark)
//        .task {
//            try? await Task.sleep(nanoseconds: 1_500_000_000)
//            withAnimation(.easeOut(duration: 0.35)) {
//                showSplashScreen = false
//            }
//        }
//    }
//
//    private func triggerSplashReplay() {
//        withAnimation(.easeIn(duration: 0.2)) {
//            showSplashScreen = true
//        }
//        Task {
//            try? await Task.sleep(nanoseconds: 1_500_000_000)
//            await MainActor.run {
//                withAnimation(.easeOut(duration: 0.35)) {
//                    showSplashScreen = false
//                }
//            }
//        }
//    }
//
//    private var splashScreenOverlay: some View {
//        GeometryReader { proxy in
//            Image("splashscreen")
//                .resizable()
//                .scaledToFill()
//                .frame(width: proxy.size.width, height: proxy.size.height)
//                .clipped()
//                .onTapGesture {
//                    withAnimation(.easeOut(duration: 0.25)) {
//                        showSplashScreen = false
//                    }
//                }
//        }
//        .ignoresSafeArea()
//    }
//
//    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
//        let isSelected = activeTab == tab
//        return Button {
//            withAnimation(.snappy(duration: 0.2)) {
//                activeTab = tab
//            }
//        } label: {
//            HStack(spacing: 4) {
//                Image(systemName: icon)
//                    .font(.caption.weight(.semibold))
//                Text(title)
//                    .font(.caption.weight(.semibold))
//            }
//            .padding(.horizontal, 10)
//            .padding(.vertical, 10)
//            .background(isSelected ? Color.purple.opacity(0.75) : Color.clear)
//            .foregroundStyle(isSelected ? .white : .white.opacity(0.72))
//            .clipShape(Capsule())
//        }
//        .buttonStyle(.plain)
//    }
//}
//
//#Preview {
//    ContentView()
//}
//
//
//
//
////import SwiftUI
////
////enum HomeTab: String, CaseIterable {
////    case search = "Home"
////    case mobile = "Mobile"
////    case web = "Web"
////    case saved = "Run"
////}
////
////struct ContentView: View {
////    @StateObject private var viewModel = BreakItViewModel()
////    @State private var activeTab: HomeTab = .search
////    @State private var showSplashScreen: Bool = true
////    @State private var showInfoSheet: Bool = false
////
////    var body: some View {
////        NavigationStack {
////            ZStack(alignment: .bottom) {
////                Group {
////                    switch activeTab {
////                    case .search:
////                        CategoryHubView(
////                            viewModel: viewModel,
////                            onSelectTab: { chosenTab in
////                                withAnimation(.snappy(duration: 0.2)) {
////                                    activeTab = chosenTab
////                                }
////                            },
////                            onOpenInfo: {
////                                showInfoSheet = true
////                            }
////                        )
////                    case .mobile:
////                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
////                    case .web:
////                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
////                    case .saved:
////                        CategoryBrowserView(platformTitle: "Saved", viewModel: viewModel)
////                    }
////                }
////                .frame(maxWidth: .infinity, maxHeight: .infinity)
////
////                if !showSplashScreen {
////                    HStack(spacing: 6) {
////                        bottomButton(tab: .search, icon: "house.fill", title: "Home")
////                        bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
////                        bottomButton(tab: .web, icon: "globe", title: "Web")
////                        bottomButton(tab: .saved, icon: "bookmark.fill", title: "Run")
////                    }
////                    .padding(6)
////                    .background(Color(red: 0.08, green: 0.09, blue: 0.14).opacity(0.92))
////                    .overlay {
////                        Capsule()
////                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
////                    }
////                    .clipShape(Capsule())
////                    .shadow(color: .black.opacity(0.45), radius: 14, y: 6)
////                    .padding(.horizontal, 16)
////                    .padding(.bottom, 10)
////                    .transition(.opacity.combined(with: .move(edge: .bottom)))
////                }
////            }
////            .overlay {
////                if showSplashScreen {
////                    splashScreenOverlay
////                        .transition(.opacity)
////                        .zIndex(10)
////                }
////            }
////            .sheet(isPresented: $showInfoSheet) {
////                AppInfoSheetView(viewModel: viewModel) {
////                    triggerSplashReplay()
////                }
////            }
////        }
////        .preferredColorScheme(.dark)
////        .task {
////            try? await Task.sleep(nanoseconds: 1_500_000_000)
////            withAnimation(.easeOut(duration: 0.35)) {
////                showSplashScreen = false
////            }
////        }
////    }
////
////    private func triggerSplashReplay() {
////        withAnimation(.easeIn(duration: 0.2)) {
////            showSplashScreen = true
////        }
////        Task {
////            try? await Task.sleep(nanoseconds: 1_500_000_000)
////            await MainActor.run {
////                withAnimation(.easeOut(duration: 0.35)) {
////                    showSplashScreen = false
////                }
////            }
////        }
////    }
////
////    private var splashScreenOverlay: some View {
////        GeometryReader { proxy in
////            Image("splashscreen")
////                .resizable()
////                .scaledToFill()
////                .frame(width: proxy.size.width, height: proxy.size.height)
////                .clipped()
////                .onTapGesture {
////                    withAnimation(.easeOut(duration: 0.25)) {
////                        showSplashScreen = false
////                    }
////                }
////        }
////        .ignoresSafeArea()
////    }
////
////    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
////        let isSelected = activeTab == tab
////        return Button {
////            withAnimation(.snappy(duration: 0.2)) {
////                activeTab = tab
////            }
////        } label: {
////            HStack(spacing: 5) {
////                Image(systemName: icon)
////                    .font(.caption.weight(.semibold))
////                Text(title)
////                    .font(.caption.weight(.semibold))
////            }
////            .padding(.horizontal, 12)
////            .padding(.vertical, 10)
////            .background(isSelected ? Color.purple.opacity(0.75) : Color.clear)
////            .foregroundStyle(isSelected ? .white : .white.opacity(0.72))
////            .clipShape(Capsule())
////        }
////        .buttonStyle(.plain)
////    }
////}
////
////#Preview {
////    ContentView()
////}
////
////
////
////
////
//////import SwiftUI
//////
//////enum HomeTab: String, CaseIterable {
//////    case search = "Home"
//////    case mobile = "Mobile"
//////    case web = "Web"
//////    case saved = "Run"
//////}
//////
//////struct ContentView: View {
//////    @StateObject private var viewModel = BreakItViewModel()
//////    @State private var activeTab: HomeTab = .search
//////    @State private var showSplashScreen: Bool = true
//////
//////    var body: some View {
//////        NavigationStack {
//////            ZStack(alignment: .bottom) {
//////                Group {
//////                    switch activeTab {
//////                    case .search:
//////                        CategoryHubView(viewModel: viewModel) { chosenTab in
//////                            withAnimation(.snappy(duration: 0.2)) {
//////                                activeTab = chosenTab
//////                            }
//////                        }
//////                    case .mobile:
//////                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
//////                    case .web:
//////                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
//////                    case .saved:
//////                        CategoryBrowserView(platformTitle: "Saved", viewModel: viewModel)
//////                    }
//////                }
//////                .frame(maxWidth: .infinity, maxHeight: .infinity)
//////
//////                if !showSplashScreen {
//////                    HStack(spacing: 6) {
//////                        bottomButton(tab: .search, icon: "house.fill", title: "Home")
//////                        bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
//////                        bottomButton(tab: .web, icon: "globe", title: "Web")
//////                        bottomButton(tab: .saved, icon: "bookmark.fill", title: "Run")
//////                    }
//////                    .padding(6)
//////                    .background(Color(red: 0.08, green: 0.09, blue: 0.14).opacity(0.92))
//////                    .overlay {
//////                        Capsule()
//////                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
//////                    }
//////                    .clipShape(Capsule())
//////                    .shadow(color: .black.opacity(0.45), radius: 14, y: 6)
//////                    .padding(.horizontal, 16)
//////                    .padding(.bottom, 10)
//////                    .transition(.opacity.combined(with: .move(edge: .bottom)))
//////                }
//////            }
//////            .overlay {
//////                if showSplashScreen {
//////                    splashScreenOverlay
//////                        .transition(.opacity)
//////                        .zIndex(10)
//////                }
//////            }
//////        }
//////        .preferredColorScheme(.dark)
//////        .task {
//////            try? await Task.sleep(nanoseconds: 1_500_000_000)
//////            withAnimation(.easeOut(duration: 0.35)) {
//////                showSplashScreen = false
//////            }
//////        }
//////    }
//////
//////    private var splashScreenOverlay: some View {
//////        GeometryReader { proxy in
//////            Image("splashscreen")
//////                .resizable()
//////                .scaledToFill()
//////                .frame(width: proxy.size.width, height: proxy.size.height)
//////                .clipped()
//////                .onTapGesture {
//////                    withAnimation(.easeOut(duration: 0.25)) {
//////                        showSplashScreen = false
//////                    }
//////                }
//////        }
//////        .ignoresSafeArea()
//////    }
//////
//////    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
//////        let isSelected = activeTab == tab
//////        return Button {
//////            withAnimation(.snappy(duration: 0.2)) {
//////                activeTab = tab
//////            }
//////        } label: {
//////            HStack(spacing: 5) {
//////                Image(systemName: icon)
//////                    .font(.caption.weight(.semibold))
//////                Text(title)
//////                    .font(.caption.weight(.semibold))
//////            }
//////            .padding(.horizontal, 12)
//////            .padding(.vertical, 10)
//////            .background(isSelected ? Color.purple.opacity(0.75) : Color.clear)
//////            .foregroundStyle(isSelected ? .white : .white.opacity(0.72))
//////            .clipShape(Capsule())
//////        }
//////        .buttonStyle(.plain)
//////    }
//////}
//////
//////#Preview {
//////    ContentView()
//////}
//////
//////
//////
//////
////////import SwiftUI
////////
////////enum HomeTab: String, CaseIterable {
////////    case search = "Home"
////////    case mobile = "Mobile"
////////    case web = "Web"
////////    case saved = "Run"
////////}
////////
////////struct ContentView: View {
////////    @StateObject private var viewModel = BreakItViewModel()
////////    @State private var activeTab: HomeTab = .search
////////
////////    var body: some View {
////////        NavigationStack {
////////            ZStack(alignment: .bottom) {
////////                Group {
////////                    switch activeTab {
////////                    case .search:
////////                        CategoryHubView(viewModel: viewModel) { chosenTab in
////////                            withAnimation(.snappy(duration: 0.2)) {
////////                                activeTab = chosenTab
////////                            }
////////                        }
////////                    case .mobile:
////////                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
////////                    case .web:
////////                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
////////                    case .saved:
////////                        CategoryBrowserView(platformTitle: "Saved", viewModel: viewModel)
////////                    }
////////                }
////////                .frame(maxWidth: .infinity, maxHeight: .infinity)
////////
////////                HStack(spacing: 6) {
////////                    bottomButton(tab: .search, icon: "house.fill", title: "Home")
////////                    bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
////////                    bottomButton(tab: .web, icon: "globe", title: "Web")
////////                    bottomButton(tab: .saved, icon: "bookmark.fill", title: "Run")
////////                }
////////                .padding(6)
////////                .background(Color(red: 0.08, green: 0.09, blue: 0.14).opacity(0.92))
////////                .overlay {
////////                    Capsule()
////////                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
////////                }
////////                .clipShape(Capsule())
////////                .shadow(color: .black.opacity(0.45), radius: 14, y: 6)
////////                .padding(.horizontal, 16)
////////                .padding(.bottom, 10)
////////            }
////////        }
////////        .preferredColorScheme(.dark)
////////    }
////////
////////    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
////////        let isSelected = activeTab == tab
////////        return Button {
////////            withAnimation(.snappy(duration: 0.2)) {
////////                activeTab = tab
////////            }
////////        } label: {
////////            HStack(spacing: 5) {
////////                Image(systemName: icon)
////////                    .font(.caption.weight(.semibold))
////////                Text(title)
////////                    .font(.caption.weight(.semibold))
////////            }
////////            .padding(.horizontal, 12)
////////            .padding(.vertical, 10)
////////            .background(isSelected ? Color.purple.opacity(0.75) : Color.clear)
////////            .foregroundStyle(isSelected ? .white : .white.opacity(0.72))
////////            .clipShape(Capsule())
////////        }
////////        .buttonStyle(.plain)
////////    }
////////}
////////
////////#Preview {
////////    ContentView()
////////}
////////
////////
////////
////////
////////
////////
//////////import SwiftUI
//////////
//////////enum HomeTab: String, CaseIterable {
//////////    case search = "Search"
//////////    case mobile = "Mobile"
//////////    case web = "Web"
//////////    case saved = "Run"
//////////}
//////////
//////////struct ContentView: View {
//////////    @StateObject private var viewModel = BreakItViewModel()
//////////    @State private var activeTab: HomeTab = .search
//////////
//////////    var body: some View {
//////////        NavigationStack {
//////////            ZStack(alignment: .bottom) {
//////////                Group {
//////////                    switch activeTab {
//////////                    case .search:
//////////                        CategoryHubView(viewModel: viewModel)
//////////                    case .mobile:
//////////                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
//////////                    case .web:
//////////                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
//////////                    case .saved:
//////////                        CategoryBrowserView(platformTitle: "Saved", viewModel: viewModel)
//////////                    }
//////////                }
//////////                .frame(maxWidth: .infinity, maxHeight: .infinity)
//////////
//////////                // Floating Pill Bottom Bar separating Mobile, Web, and Saved Release Run
//////////                HStack(spacing: 6) {
//////////                    bottomButton(tab: .search, icon: "magnifyingglass", title: "Search")
//////////                    bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
//////////                    bottomButton(tab: .web, icon: "globe", title: "Web")
//////////                    bottomButton(tab: .saved, icon: "bookmark", title: "Run")
//////////                }
//////////                .padding(6)
//////////                .background(.ultraThinMaterial)
//////////                .clipShape(Capsule())
//////////                .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
//////////                .padding(.horizontal, 16)
//////////                .padding(.bottom, 10)
//////////            }
//////////        }
//////////    }
//////////
//////////    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
//////////        let isSelected = activeTab == tab
//////////        return Button {
//////////            withAnimation(.snappy(duration: 0.2)) {
//////////                activeTab = tab
//////////            }
//////////        } label: {
//////////            HStack(spacing: 5) {
//////////                Image(systemName: icon)
//////////                    .font(.caption.weight(.semibold))
//////////                Text(title)
//////////                    .font(.caption.weight(.semibold))
//////////            }
//////////            .padding(.horizontal, 12)
//////////            .padding(.vertical, 10)
//////////            .background(isSelected ? Color.accentColor : Color.clear)
//////////            .foregroundStyle(isSelected ? .white : .primary)
//////////            .clipShape(Capsule())
//////////        }
//////////        .buttonStyle(.plain)
//////////    }
//////////}
//////////
//////////#Preview {
//////////    ContentView()
//////////}
//////////
//////////
//////////
//////////
////////////import SwiftUI
////////////
////////////enum HomeTab: String, CaseIterable {
////////////    case search = "Search"
////////////    case mobile = "Mobile"
////////////    case web = "Web"
////////////}
////////////
////////////struct ContentView: View {
////////////    @StateObject private var viewModel = BreakItViewModel()
////////////    @State private var activeTab: HomeTab = .search
////////////
////////////    var body: some View {
////////////        NavigationStack {
////////////            ZStack(alignment: .bottom) {
////////////                Group {
////////////                    switch activeTab {
////////////                    case .search:
////////////                        CategoryHubView(viewModel: viewModel)
////////////                    case .mobile:
////////////                        CategoryBrowserView(platformTitle: "Mobile", viewModel: viewModel)
////////////                    case .web:
////////////                        CategoryBrowserView(platformTitle: "Web", viewModel: viewModel)
////////////                    }
////////////                }
////////////                .frame(maxWidth: .infinity, maxHeight: .infinity)
////////////
////////////                // Floating Pill Bottom Bar separating Mobile and Web
////////////                HStack(spacing: 8) {
////////////                    bottomButton(tab: .search, icon: "magnifyingglass", title: "Search")
////////////                    bottomButton(tab: .mobile, icon: "iphone", title: "Mobile")
////////////                    bottomButton(tab: .web, icon: "globe", title: "Web")
////////////                }
////////////                .padding(6)
////////////                .background(.ultraThinMaterial)
////////////                .clipShape(Capsule())
////////////                .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
////////////                .padding(.horizontal, 24)
////////////                .padding(.bottom, 10)
////////////            }
////////////        }
////////////    }
////////////
////////////    private func bottomButton(tab: HomeTab, icon: String, title: String) -> some View {
////////////        let isSelected = activeTab == tab
////////////        return Button {
////////////            withAnimation(.snappy(duration: 0.2)) {
////////////                activeTab = tab
////////////            }
////////////        } label: {
////////////            HStack(spacing: 6) {
////////////                Image(systemName: icon)
////////////                    .font(.subheadline.weight(.semibold))
////////////                Text(title)
////////////                    .font(.subheadline.weight(.semibold))
////////////            }
////////////            .padding(.horizontal, 16)
////////////            .padding(.vertical, 10)
////////////            .background(isSelected ? Color.accentColor : Color.clear)
////////////            .foregroundStyle(isSelected ? .white : .primary)
////////////            .clipShape(Capsule())
////////////        }
////////////        .buttonStyle(.plain)
////////////    }
////////////}
////////////
////////////#Preview {
////////////    ContentView()
////////////}
////////////
//////////////import SwiftUI
//////////////
//////////////struct ContentView: View {
//////////////    @StateObject private var viewModel = BreakItViewModel()
//////////////    
//////////////    var body: some View {
//////////////        CategoryHubView(viewModel: viewModel)
//////////////    }
//////////////}
//////////////
//////////////#Preview {
//////////////    ContentView()
//////////////}
//////////////
////////////////Make this the baseline and add a feature to write the code for platforms
