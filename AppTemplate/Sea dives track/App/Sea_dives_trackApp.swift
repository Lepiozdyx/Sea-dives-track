import SwiftUI
import SwiftData

struct Sea_dives_trackApp: View {
    var body: some View {
        LoadingScreen()
            .preferredColorScheme(.light)
            .modelContainer(for: [
                DiveModel.self,
                ItemModel.self,
            ])
    }
}
