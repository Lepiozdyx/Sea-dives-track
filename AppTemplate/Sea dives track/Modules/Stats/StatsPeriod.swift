import SwiftUI
import SwiftData
import Charts

// MARK: - Colors

private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
private let cardBackground = Color.white.opacity(0.04)

// MARK: - Period

enum StatsPeriod: String, CaseIterable {
    case entirePeriod, month, year
    
    var title: String {
        switch self {
        case .entirePeriod: return "entire period"
        case .month: return "month"
        case .year: return "year"
        }
    }
}

// MARK: - Mood Colors

private func moodColor(_ feeling: Feeling) -> Color {
    switch feeling {
    case .awe: return oceanAccent
    case .excitement: return Color(red: 1.0, green: 0.6, blue: 0.5)
    case .calm: return Color(red: 0.75, green: 0.6, blue: 0.95)
    case .meditation: return Color(red: 0.55, green: 0.45, blue: 0.9)
    case .anxiety: return Color(red: 0.4, green: 0.85, blue: 0.75)
    case .neutral: return Color(red: 0.6, green: 0.7, blue: 0.8)
    }
}

private func moodEmoji(_ feeling: Feeling) -> String {
    switch feeling {
    case .awe: return "🤩"
    case .excitement: return "🤗"
    case .calm: return "😌"
    case .meditation: return "🧘"
    case .anxiety: return "😰"
    case .neutral: return "😐"
    }
}

// MARK: - Stats View

struct StatsView: View {
    @Query(sort: \DiveModel.date) private var allDives: [DiveModel]
    
    @State private var period: StatsPeriod = .month
    
    private let calendar = Calendar(identifier: .gregorian)
    
    // MARK: - Filtered dives
    
    private var dives: [DiveModel] {
        let now = Date()
        switch period {
        case .entirePeriod:
            return allDives
        case .month:
            return allDives.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .month) }
        case .year:
            return allDives.filter { calendar.isDate($0.date, equalTo: now, toGranularity: .year) }
        }
    }
    
    // MARK: - Metrics
    
    private var totalDives: Int { dives.count }
    private var totalTime: Int { dives.reduce(0) { $0 + $1.duration } }
    private var avgDepth: Int {
        guard !dives.isEmpty else { return 0 }
        return dives.reduce(0) { $0 + $1.depth } / dives.count
    }
    private var maxDepth: Int { dives.map { $0.depth }.max() ?? 0 }
    
    // MARK: - Mood distribution
    
    private var moodCounts: [(feeling: Feeling, count: Int, percent: Int)] {
        let total = dives.count
        guard total > 0 else { return [] }
        
        let groups = Dictionary(grouping: dives, by: { $0.feeling })
        let result = Feeling.allCases.compactMap { f -> (Feeling, Int, Int)? in
            guard let divesForFeeling = groups[f], !divesForFeeling.isEmpty else { return nil }
            let percent = Int(round(Double(divesForFeeling.count) / Double(total) * 100))
            return (f, divesForFeeling.count, percent)
        }
        return result.sorted { $0.1 > $1.1 }
    }
    
    // MARK: - Chart data
    
    private var chartData: [(date: Date, count: Int)] {
        let groups = Dictionary(grouping: dives, by: { calendar.startOfDay(for: $0.date) })
        return groups.map { ($0.key, $0.value.count) }.sorted { $0.0 < $1.0 }
    }
    
    private var chartXRange: (Date, Date)? {
        let now = Date()
        switch period {
        case .month:
            guard let interval = calendar.dateInterval(of: .month, for: now) else { return nil }
            return (interval.start, interval.end)
        case .year:
            guard let interval = calendar.dateInterval(of: .year, for: now) else { return nil }
            return (interval.start, interval.end)
        case .entirePeriod:
            guard let first = allDives.first?.date, let last = allDives.last?.date else { return nil }
            return (first, last)
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                // Title
                Text("Dive Statistics")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 55.fitH + 10)
                
                // Period filter
                HStack(spacing: 10) {
                    ForEach(StatsPeriod.allCases, id: \.self) { p in
                        periodChip(p)
                    }
                }
                .padding(.horizontal, 20)
                
                // Metrics
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        metricCard(value: "\(totalDives)", label: "Total Dives")
                        metricCard(value: "\(totalTime) min", label: "Total Time")
                    }
                    HStack(spacing: 12) {
                        metricCard(value: "\(avgDepth)m", label: "Avg Depth")
                        metricCard(value: "\(maxDepth)m", label: "Max Depth")
                    }
                }
                .padding(.horizontal, 20)
                
                // Dives Over Time
                chartCard
                
                // Mood donut
                moodDonutCard
                
                // Mood distribution list
                moodListCard
                
                Spacer(minLength: 120)
            }
        }
        .bg()
    }
    
    // MARK: - Period Chip
    
    private func periodChip(_ p: StatsPeriod) -> some View {
        let isSelected = period == p
        return Button {
            period = p
        } label: {
            Text(p.title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .white.opacity(0.6))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? oceanAccent.opacity(0.3) : Color.white.opacity(0.05))
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? oceanAccent : Color.white.opacity(0.1), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Metric Card
    
    private func metricCard(value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(oceanAccent)
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
    
    // MARK: - Chart
    
    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Dives Over Time")
                .font(.headline)
                .foregroundColor(.white)
            
            if chartData.isEmpty {
                Text("No data")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.4))
                    .frame(maxWidth: .infinity, minHeight: 140)
            } else {
                Chart {
                    ForEach(chartData, id: \.date) { item in
                        BarMark(
                            x: .value("Date", item.date, unit: chartUnit),
                            y: .value("Dives", item.count)
                        )
                        .foregroundStyle(oceanAccent)
                        .cornerRadius(2)
                    }
                }
                .chartXScale(domain: chartDomain)
                .chartXAxis {
                    AxisMarks(values: xAxisValues) { value in
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                Text(xAxisLabel(for: date))
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.5))
                            }
                        }
                        AxisGridLine()
                            .foregroundStyle(Color.white.opacity(0.05))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine()
                            .foregroundStyle(Color.white.opacity(0.05))
                        AxisValueLabel()
                            .foregroundStyle(Color.white.opacity(0.5))
                    }
                }
                .frame(height: 160)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
    
    private var chartUnit: Calendar.Component {
        switch period {
        case .month: return .day
        case .year, .entirePeriod: return .month
        }
    }
    
    // Chart X domain: month shows current month, year/entirePeriod shows current year
    private var chartDomain: ClosedRange<Date> {
        let now = Date()
        switch period {
        case .month:
            let interval = calendar.dateInterval(of: .month, for: now) ?? DateInterval(start: now, end: now)
            return interval.start...interval.end
        case .year, .entirePeriod:
            let interval = calendar.dateInterval(of: .year, for: now) ?? DateInterval(start: now, end: now)
            return interval.start...interval.end
        }
    }
    
    // Where to place axis labels
    private var xAxisValues: [Date] {
        let now = Date()
        switch period {
        case .month:
            // Days with interval — 1, 8, 15, 22, 29 (roughly every week)
            guard let interval = calendar.dateInterval(of: .month, for: now),
                  let daysInMonth = calendar.range(of: .day, in: .month, for: now)?.count
            else { return [] }
            let start = interval.start
            var dates: [Date] = []
            for day in stride(from: 1, through: daysInMonth, by: 7) {
                if let d = calendar.date(byAdding: .day, value: day - 1, to: start) {
                    dates.append(d)
                }
            }
            return dates
        case .year, .entirePeriod:
            // All 12 months of current year
            guard let interval = calendar.dateInterval(of: .year, for: now) else { return [] }
            var dates: [Date] = []
            for m in 0..<12 {
                if let d = calendar.date(byAdding: .month, value: m, to: interval.start) {
                    dates.append(d)
                }
            }
            return dates
        }
    }
    
    private func xAxisLabel(for date: Date) -> String {
        let f = DateFormatter()
        switch period {
        case .month:
            f.dateFormat = "d MMM"
        case .year, .entirePeriod:
            f.dateFormat = "MMM"
        }
        return f.string(from: date)
    }
    
    // MARK: - Mood Donut
    
    private var moodDonutCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Mood Distribution")
                .font(.headline)
                .foregroundColor(.white)
            
            if moodCounts.isEmpty {
                Text("No data")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.4))
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else {
                donutChart
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
    
    private var donutChart: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let total = moodCounts.reduce(0) { $0 + $1.count }
            
            ZStack {
                ForEach(Array(moodCounts.enumerated()), id: \.offset) { index, item in
                    let startAngle = angleFor(index: index, total: total)
                    let endAngle = angleFor(index: index + 1, total: total)
                    
                    Circle()
                        .trim(from: startAngle, to: endAngle)
                        .stroke(
                            moodColor(item.feeling),
                            style: StrokeStyle(lineWidth: 28, lineCap: .butt)
                        )
                        .frame(width: size - 28, height: size - 28)
                        .rotationEffect(.degrees(-90))
                }
            }
            .frame(width: size, height: size)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private func angleFor(index: Int, total: Int) -> CGFloat {
        guard total > 0 else { return 0 }
        let sum = moodCounts.prefix(index).reduce(0) { $0 + $1.count }
        // Leave 2% gaps between segments
        let gap: CGFloat = 0.01
        let raw = CGFloat(sum) / CGFloat(total)
        return raw + (index > 0 ? gap : 0)
    }
    
    // MARK: - Mood List
    
    private var moodListCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Mood Distribution")
                .font(.headline)
                .foregroundColor(.white)
            
            if moodCounts.isEmpty {
                Text("No data")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.4))
            } else {
                VStack(spacing: 12) {
                    ForEach(Array(moodCounts.enumerated()), id: \.offset) { _, item in
                        moodRow(item)
                    }
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
    
    private func moodRow(_ item: (feeling: Feeling, count: Int, percent: Int)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                HStack(spacing: 8) {
                    Text(moodEmoji(item.feeling))
                        .font(.system(size: 16))
                    Text(item.feeling.title)
                        .font(.subheadline)
                        .foregroundColor(.white)
                }
                Spacer()
                Text("\(item.percent)%")
                    .font(.subheadline)
                    .foregroundColor(oceanAccent)
            }
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(moodColor(item.feeling))
                        .frame(width: geo.size.width * CGFloat(item.percent) / 100, height: 6)
                }
            }
            .frame(height: 6)
        }
    }
}
