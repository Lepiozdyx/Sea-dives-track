import SwiftUI

// MARK: - Reusable Dive Card

struct DiveCardView: View {
    let dive: DiveModel
    
    private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
    
    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM dd, yyyy"
        return f.string(from: date)
    }
    
    private func feelingEmoji(_ feeling: Feeling) -> String {
        switch feeling {
        case .awe: return "🤩"
        case .calm: return "😌"
        case .anxiety: return "😰"
        case .excitement: return "🤗"
        case .meditation: return "🧘"
        case .neutral: return "😐"
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(oceanAccent)
                            .font(.system(size: 16))
                        Text(dive.location.isEmpty ? "Unknown Location" : dive.location)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    
                    Text(formatDate(dive.date))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
                
                Spacer()
                
                Text(feelingEmoji(dive.feeling))
                    .font(.system(size: 28))
            }
            
            // Stats
            HStack(spacing: 20) {
                HStack(spacing: 6) {
                    Image(systemName: "speedometer")
                        .foregroundColor(oceanAccent)
                        .font(.system(size: 13))
                    Text("\(dive.depth)m")
                        .font(.subheadline)
                        .foregroundColor(.white)
                }
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .foregroundColor(oceanAccent)
                        .font(.system(size: 13))
                    Text("\(dive.duration) min")
                        .font(.subheadline)
                        .foregroundColor(.white)
                }
                Text("\(dive.whatDidSee.count) species")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            // Creatures chips
            if !dive.whatDidSee.isEmpty {
                HStack(spacing: 6) {
                    ForEach(Array(dive.whatDidSee.prefix(3)), id: \.self) { creature in
                        Text(creature.title)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.08))
                            )
                            .overlay(
                                Capsule()
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    }
                    
                    if dive.whatDidSee.count > 3 {
                        Text("+\(dive.whatDidSee.count - 3) more")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(oceanAccent.opacity(0.3), lineWidth: 1)
        )
    }
}
