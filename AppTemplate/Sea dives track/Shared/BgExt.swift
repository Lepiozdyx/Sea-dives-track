import SwiftUI

extension View {
    func bg() -> some View {
        self.background(
            Color(.appBlue)
                .scaledToFill()
                .ignoresSafeArea()
        )
    }
}


extension View {
    func onboardBg() -> some View {
        self.background(
            Image(.onboardBg)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        )
    }
}
