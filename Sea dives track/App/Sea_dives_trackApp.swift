import SwiftUI
import SwiftData

@main
struct Sea_dives_trackApp: App {
    var body: some Scene {
        WindowGroup {
            LoadingScreen()
                .preferredColorScheme(.light)
        }
        .modelContainer(for: [
            DiveModel.self,
            ItemModel.self,
        ])
    }
}
