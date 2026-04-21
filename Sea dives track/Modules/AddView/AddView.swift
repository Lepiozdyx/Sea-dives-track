import SwiftUI
import SwiftData

// MARK: - Colors

private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
private let cardBackground = Color.white.opacity(0.04)
private let fieldBackground = Color.white.opacity(0.06)

// MARK: - Helpers

extension Feeling {
    var title: String {
        switch self {
        case .awe: return "Awe"
        case .calm: return "Calm"
        case .anxiety: return "Anxiety"
        case .excitement: return "Excitement"
        case .meditation: return "Meditation"
        case .neutral: return "Neutral"
        }
    }
    
    var icon: String {
        switch self {
        case .awe: return "star"
        case .calm: return "wind"
        case .anxiety: return "face.dashed"
        case .excitement: return "face.smiling"
        case .meditation: return "heart"
        case .neutral: return "circle"
        }
    }
}

extension WhatDidSee {
    var title: String {
        switch self {
        case .clownfish: return "Clownfish"
        case .seaTurtle: return "Sea Turtle"
        case .mantaRay: return "Manta Ray"
        case .octopus: return "Octopus"
        case .dolphin: return "Dolphin"
        case .whaleShark: return "Whale Shark"
        case .jellyfish: return "Jellyfish"
        case .seahorse: return "Seahorse"
        case .morayEel: return "Moray Eel"
        case .lionfish: return "Lionfish"
        case .barracuda: return "Barracuda"
        case .stingray: return "Stingray"
        }
    }
    
    var emoji: String {
        switch self {
        case .clownfish: return "🐠"
        case .seaTurtle: return "🐢"
        case .mantaRay: return "🐟"
        case .octopus: return "🐙"
        case .dolphin: return "🐬"
        case .whaleShark: return "🐋"
        case .jellyfish: return "🪼"
        case .seahorse: return "🐡"
        case .morayEel: return "🐍"
        case .lionfish: return "🐡"
        case .barracuda: return "🐟"
        case .stingray: return "🐟"
        }
    }
}

// MARK: - Add View

struct AddView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State private var step: Int = 0
    
    // Step 1
    @State private var date: Date = .now
    @State private var location: String = ""
    @State private var depth: String = "15"
    @State private var duration: String = "45"
    @State private var temperature: String = "24"
    @State private var visability: String = "15"
    
    // Step 2
    @State private var feeling: Feeling? = nil
    @State private var whatDidSee: Set<WhatDidSee> = []
    @State private var notes: String = ""
    
    var body: some View {
        ZStack {
            if step == 0 {
                stepOne
                    .hideKeyboardOnTap()
            } else {
                stepTwo
                    .hideKeyboardOnTap()
            }
        }
        .bg()
    }
    
    // MARK: - Step 1: New Dive
    
    private var stepOne: some View {
        VStack(spacing: 0) {
            // Title
            Text("New Dive")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 55.fitH + 20)
                .padding(.bottom, 20)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Date & Time
                    fieldGroup(label: "Date & Time") {
                        HStack(spacing: 10) {
                            // Date section
                            GeometryReader { geo in
                                ZStack {
                                    HStack {
                                        Text(formattedDateOnly)
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: "calendar")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .padding(.horizontal, 14)
                                    
                                    DatePicker("", selection: $date, displayedComponents: [.date])
                                        .labelsHidden()
                                        .frame(width: 120, height: 40)
                                        .scaleEffect(CGSize(width: geo.size.width / 120, height: geo.size.height / 40), anchor: .center)
                                        .blendMode(.destinationOver)
                                }
                                .frame(width: geo.size.width, height: geo.size.height)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(fieldBackground)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .frame(height: 48)
                            
                            // Time section
                            GeometryReader { geo in
                                ZStack {
                                    HStack {
                                        Text(formattedTimeOnly)
                                            .font(.subheadline)
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: "clock")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                    .padding(.horizontal, 14)
                                    
                                    DatePicker("", selection: $date, displayedComponents: [.hourAndMinute])
                                        .labelsHidden()
                                        .frame(width: 80, height: 40)
                                        .scaleEffect(CGSize(width: geo.size.width / 80, height: geo.size.height / 40), anchor: .center)
                                        .blendMode(.destinationOver)
                                }
                                .frame(width: geo.size.width, height: geo.size.height)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(fieldBackground)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .frame(height: 48)
                        }
                    }
                    
                    // Location
                    fieldGroup(label: "Location") {
                        TextField(
                            "",
                            text: $location,
                            prompt: Text("e.g., Great Barrier Reef").foregroundColor(.white.opacity(0.4))
                        )
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(fieldBackground)
                        )
                    }
                    
                    // Depth & Duration
                    HStack(spacing: 14) {
                        fieldGroup(label: "Depth (m)") {
                            numberField($depth)
                        }
                        fieldGroup(label: "Duration (min)") {
                            numberField($duration)
                        }
                    }
                    
                    // Temperature & Visibility
                    HStack(spacing: 14) {
                        fieldGroup(label: "Temperature (°C)") {
                            numberField($temperature)
                        }
                        fieldGroup(label: "Visibility (m)") {
                            numberField($visability)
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
                .padding(.bottom, 20)
            }
            
            // Next Button
            Button {
                step = 1
            } label: {
                Text("Next")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.black.opacity(0.85))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.7, green: 1.0, blue: 0.95), oceanAccent],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(color: oceanAccent.opacity(0.5), radius: 20, x: 0, y: 0)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 120)
        }
    }
    
    // MARK: - Step 2: Emotions & Creatures
    
    private var stepTwo: some View {
        VStack(spacing: 0) {
            Text("Emotions & Creatures")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 55.fitH + 20)
                .padding(.bottom, 20)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    // How did you feel?
                    VStack(alignment: .leading, spacing: 14) {
                        Text("How did you feel?")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ], spacing: 10) {
                            ForEach(Feeling.allCases, id: \.self) { f in
                                feelingCard(f)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(cardBackground)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    
                    // What did you see?
                    VStack(alignment: .leading, spacing: 12) {
                        Text("What did you see?")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ], spacing: 10) {
                            ForEach(WhatDidSee.allCases, id: \.self) { creature in
                                creatureChip(creature)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(cardBackground)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                    
                    // Notes
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Notes")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        TextEditor(text: $notes)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .frame(height: 100)
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(fieldBackground)
                            )
                            .overlay(alignment: .topLeading) {
                                if notes.isEmpty {
                                    Text("What do you remember?")
                                        .foregroundColor(.white.opacity(0.4))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 18)
                                        .allowsHitTesting(false)
                                }
                            }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(cardBackground)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            
            // Back & Save Dive
            HStack(spacing: 12) {
                Button {
                    step = 0
                } label: {
                    Text("Back")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.08))
                        )
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        )
                }
                
                Button {
                    saveDive()
                } label: {
                    Text("Save Dive")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.black.opacity(0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.7, green: 1.0, blue: 0.95), oceanAccent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .shadow(color: oceanAccent.opacity(0.4), radius: 15, x: 0, y: 0)
                }
                .disabled(feeling == nil)
                .opacity(feeling == nil ? 0.5 : 1)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 120)
        }
    }
    
    // MARK: - Subviews
    
    private func fieldGroup<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.85))
            content()
        }
    }
    
    private func numberField(_ binding: Binding<String>) -> some View {
        TextField("", text: binding)
            .keyboardType(.numberPad)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(fieldBackground)
            )
    }
    
    private func feelingCard(_ f: Feeling) -> some View {
        let isSelected = feeling == f
        return Button {
            feeling = f
        } label: {
            VStack(spacing: 8) {
                Image(systemName: f.icon)
                    .font(.system(size: 22))
                    .foregroundColor(isSelected ? oceanAccent : .white.opacity(0.7))
                Text(f.title)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white : .white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(fieldBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? oceanAccent : Color.white.opacity(0.08), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func creatureChip(_ creature: WhatDidSee) -> some View {
        let isSelected = whatDidSee.contains(creature)
        return Button {
            if isSelected {
                whatDidSee.remove(creature)
            } else {
                whatDidSee.insert(creature)
            }
        } label: {
            HStack(spacing: 8) {
                Text(creature.emoji)
                    .font(.system(size: 16))
                Text(creature.title)
                    .font(.caption)
                    .foregroundColor(.white)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? oceanAccent.opacity(0.2) : Color.white.opacity(0.05))
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? oceanAccent : Color.white.opacity(0.1), lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helpers
    
    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy / HH:mm"
        return f.string(from: date)
    }
    
    private var formattedDateOnly: String {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy"
        return f.string(from: date)
    }
    
    private var formattedTimeOnly: String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }
    
    private func saveDive() {
        guard let feeling = feeling else { return }
        let dive = DiveModel(
            date: date,
            location: location,
            depth: Int(depth) ?? 0,
            duration: Int(duration) ?? 0,
            temperature: Double(temperature) ?? 0,
            visability: Int(visability) ?? 0,
            feeling: feeling,
            whatDidSee: Array(whatDidSee),
            notes: notes.isEmpty ? nil : notes
        )
        modelContext.insert(dive)
        
        // Reset and go back to step 0
        resetForm()
    }
    
    private func resetForm() {
        step = 0
        date = .now
        location = ""
        depth = "15"
        duration = "45"
        temperature = "24"
        visability = "15"
        feeling = nil
        whatDidSee = []
        notes = ""
    }
}
