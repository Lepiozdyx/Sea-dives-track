import SwiftUI

// MARK: - Tab Model

enum OceanTab: String, CaseIterable {
    case calendar = "Calendar"
    case archive = "Archive"
    case add = "Add"
    case stats = "Stats"
    case creatures = "Creatures"
    
    var icon: String {
        switch self {
        case .calendar: return "calendar"
        case .archive: return "archivebox"
        case .add: return "plus"
        case .stats: return "chart.bar"
        case .creatures: return "fish"
        }
    }
}
// MARK: - Colors

private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
private let oceanBackground = Color(red: 0.18, green: 0.55, blue: 0.55)
private let tabBarBackground = Color(red: 0.15, green: 0.32, blue: 0.38).opacity(0.7)

// MARK: - Custom Tab Bar

struct OceanTabBar: View {
    @Binding var selectedTab: OceanTab
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(OceanTab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(tabBarBackground)
                .background(
                    Capsule()
                        .fill(.ultraThinMaterial)
                )
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
        .fixedSize(horizontal: true, vertical: false)
    }
    
    @ViewBuilder
    private func tabButton(_ tab: OceanTab) -> some View {
        let isSelected = selectedTab == tab
        let isPlus = tab == .add
        
        Button {
            selectedTab = tab
        } label: {
            if isPlus {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    oceanAccent.opacity(0.55),
                                    oceanAccent.opacity(0.2),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 22,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                        .blur(radius: 6)
                    
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.8, green: 1.0, blue: 0.95),
                                    oceanAccent
                                ],
                                center: UnitPoint(x: 0.3, y: 0.3),
                                startRadius: 2,
                                endRadius: 40
                            )
                        )
                        .frame(width: 64, height: 64)
                    
                    Image(systemName: tab.icon)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(.black.opacity(0.9))
                }
                .frame(width: 70, height: 64)
            } else {
                VStack(spacing: 4) {
                    Image(systemName: tab.icon)
                        .font(.system(size: 22, weight: .regular))
                        .foregroundColor(isSelected ? oceanAccent : .white.opacity(0.75))
                    
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? .white : .white.opacity(0.75))
                }
                .frame(width: 70, height: 64)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Main View

struct TabView: View {
    @State private var selectedTab: OceanTab = .add
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .calendar:
                    CalendarView()
                case .archive:
                    ArchiveView()
                case .add:
                    AddView()
                case .stats:
                    StatsView()
                case .creatures:
                    CreaturesView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            OceanTabBar(selectedTab: $selectedTab)
                .padding(.bottom, 20)
        }
    }
}
