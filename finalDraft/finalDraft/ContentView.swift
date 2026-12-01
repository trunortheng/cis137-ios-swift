import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = BreakItViewModel()
    
    var body: some View {
        CategoryHubView(viewModel: viewModel)
    }
}

#Preview {
    ContentView()
}
