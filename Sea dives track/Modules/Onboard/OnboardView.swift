import SwiftUI
import Observation
import SwiftData

@Observable
class OnboardViewModel {
    var state: OnboardState = .first
}

struct OnboardView: View {
    var onEnd: () -> Void
    @State private var viewModel = OnboardViewModel()
    var isSE: Bool { UIScreen.isIphoneSEClassic }
    @State var isAuthAveilable: Bool = false
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button(action: { onEnd() }) {
                    Text("Skip")
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 20.fitW)
            .padding(.top, 55.fitH)
            
            Spacer()
            
            if isSE {
                Image(viewModel.state.rawValue)
                    .resizable()
                    .scaledToFit()
                    .padding()
                    .padding(.top)
            } else {
                Image(viewModel.state.rawValue)
                    .resizable()
                    .scaledToFit()
            }
            
            
            Button(action: {
                switch viewModel.state {
                case .first:
                    viewModel.state = .second
                case .second:
                    viewModel.state = .third
                case .third:
                    onEnd()
                }
            }) {
                switch viewModel.state {
                case .first:
                    Image(.nextBtn)
                        .resizable().scaledToFit().frame(height: 100.fitH)
                case .second:
                    Image(.nextBtn)
                        .resizable().scaledToFit().frame(height: 100.fitH)
                case .third:
                    Image(.startBtn)
                    .resizable().scaledToFit().frame(height: 100.fitH)
                }
            }
            .padding(.bottom, 20.fitH)
            
            Spacer()
        }
        .onboardBg()
    }
}

enum OnboardState: String, CaseIterable {
    case first, second, third
}
