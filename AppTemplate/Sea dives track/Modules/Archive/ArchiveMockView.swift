import SwiftUI
import SwiftData

struct ArchiveView: View {
    @Query(sort: \DiveModel.date, order: .reverse) private var dives: [DiveModel]
    
    @State private var searchText: String = ""
    
    private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
    
    private var filteredDives: [DiveModel] {
        let query = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !query.isEmpty else { return dives }
        return dives.filter { dive in
            if dive.location.lowercased().contains(query) { return true }
            if dive.whatDidSee.contains(where: { $0.title.lowercased().contains(query) }) { return true }
            return false
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // Title
            Text("Dive Archive")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 55.fitH + 10)
            
            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.5))
                
                TextField(
                    "",
                    text: $searchText,
                    prompt: Text("Search location or creatures...")
                        .foregroundColor(.white.opacity(0.4))
                )
                .foregroundColor(.white)
                .autocorrectionDisabled()
                
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.4))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 20)
            
            // Results
            if filteredDives.isEmpty {
                VStack(spacing: 12) {
                    Spacer(minLength: 60)
                    Image(systemName: dives.isEmpty ? "tray" : "magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundColor(.white.opacity(0.3))
                    Text(dives.isEmpty ? "No dives yet" : "No results found")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.5))
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredDives) { dive in
                            DiveCardView(dive: dive)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 120)
                }
            }
        }
        .hideKeyboardOnTap()
        .bg()
    }
}
