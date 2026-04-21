import SwiftUI
import SwiftData

// MARK: - Colors

private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
private let cardBackground = Color.white.opacity(0.04)
private let dayBackground = Color.white.opacity(0.05)

// MARK: - Calendar View

struct CalendarView: View {
    @Query(sort: \DiveModel.date) private var dives: [DiveModel]
    
    @State private var displayedMonth: Date = .now
    @State private var selectedDate: Date? = nil
    
    private let calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 1 // Sunday
        return c
    }()
    
    private var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "LLLL yyyy"
        return f.string(from: displayedMonth).capitalized
    }
    
    private var daysInMonth: [DayCell] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))
        else { return [] }
        
        let firstWeekday = calendar.component(.weekday, from: firstOfMonth)
        let leadingEmpty = (firstWeekday - calendar.firstWeekday + 7) % 7
        
        var cells: [DayCell] = []
        for _ in 0..<leadingEmpty {
            cells.append(DayCell(day: nil, date: nil))
        }
        for day in range {
            let date = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth)
            cells.append(DayCell(day: day, date: date))
        }
        return cells
    }
    
    private var weekdaySymbols: [String] {
        let full = ["S", "M", "T", "W", "T", "F", "S"]
        return full
    }
    
    private var selectedDives: [DiveModel] {
        guard let selectedDate else { return [] }
        return dives.filter { calendar.isDate($0.date, inSameDayAs: selectedDate) }
    }
    
    private func hasDive(on date: Date) -> Bool {
        dives.contains(where: { calendar.isDate($0.date, inSameDayAs: date) })
    }
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Title
                Text("Dive Calendar")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 55.fitH + 10)
                
                // Calendar Card
                VStack(spacing: 16) {
                    // Header
                    HStack {
                        monthNavButton(icon: "chevron.left") {
                            if let prev = calendar.date(byAdding: .month, value: -1, to: displayedMonth) {
                                displayedMonth = prev
                                selectedDate = nil
                            }
                        }
                        
                        Spacer()
                        
                        Text(monthTitle)
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        monthNavButton(icon: "chevron.right") {
                            if let next = calendar.date(byAdding: .month, value: 1, to: displayedMonth) {
                                displayedMonth = next
                                selectedDate = nil
                            }
                        }
                    }
                    
                    // Weekday symbols
                    HStack(spacing: 0) {
                        ForEach(weekdaySymbols.indices, id: \.self) { i in
                            Text(weekdaySymbols[i])
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.4))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    
                    // Days grid
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7),
                        spacing: 8
                    ) {
                        ForEach(daysInMonth.indices, id: \.self) { i in
                            dayCellView(daysInMonth[i])
                        }
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(cardBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
                .padding(.horizontal, 20)
                
                // Dive Details
                if !selectedDives.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(selectedDives) { dive in
                            DiveCardView(dive: dive)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 120)
            }
        }
        .bg()
    }
    
    // MARK: - Day Cell
    
    @ViewBuilder
    private func dayCellView(_ cell: DayCell) -> some View {
        if let day = cell.day, let date = cell.date {
            let isSelected = selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false
            let hasDiveOnDay = hasDive(on: date)
            
            Button {
                if hasDiveOnDay {
                    selectedDate = date
                } else {
                    selectedDate = nil
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(isSelected ? oceanAccent.opacity(0.25) : dayBackground)
                    
                    if isSelected {
                        Circle()
                            .stroke(oceanAccent, lineWidth: 1.5)
                    }
                    
                    VStack(spacing: 1) {
                        Text("\(day)")
                            .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                            .foregroundColor(.white)
                        
                        if hasDiveOnDay {
                            Circle()
                                .fill(oceanAccent)
                                .frame(width: 4, height: 4)
                        }
                    }
                }
                .frame(height: 40)
            }
            .buttonStyle(.plain)
        } else {
            Color.clear.frame(height: 40)
        }
    }
    
    // MARK: - Month Nav Button
    
    private func monthNavButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color.white.opacity(0.08)))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Day Cell Model

private struct DayCell {
    let day: Int?
    let date: Date?
}
