import SwiftUI
import SwiftData

// MARK: - Colors

private let oceanAccent = Color(red: 0.55, green: 0.95, blue: 0.85)
private let cardBackground = Color.white.opacity(0.04)
private let fieldBackground = Color.white.opacity(0.06)

// MARK: - Helpers

extension ItemCategory {
    var title: String {
        switch self {
        case .fish: return "Fish"
        case .mammals: return "Mammals"
        case .reptiles: return "Reptiles"
        case .invertebrates: return "Invertebrates"
        case .rays: return "Rays"
        }
    }
    
    var emoji: String {
        switch self {
        case .fish: return "🐠"
        case .mammals: return "🐬"
        case .reptiles: return "🐢"
        case .invertebrates: return "🐙"
        case .rays: return "🐟"
        }
    }
}

// MARK: - Category Filter

private enum CategoryFilter: Hashable {
    case all
    case category(ItemCategory)
    
    var title: String {
        switch self {
        case .all: return "All"
        case .category(let c): return c.title
        }
    }
    
    static var allCases: [CategoryFilter] {
        [.all] + ItemCategory.allCases.map { .category($0) }
    }
}

// MARK: - Creatures View

struct CreaturesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ItemModel.title) private var items: [ItemModel]
    
    @State private var searchText: String = ""
    @State private var selectedFilter: CategoryFilter = .all
    @State private var showAddSheet = false
    
    private var filteredItems: [ItemModel] {
        let query = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        return items.filter { item in
            let matchesQuery = query.isEmpty
                || item.title.lowercased().contains(query)
                || item.subtitle.lowercased().contains(query)
            let matchesCategory: Bool
            switch selectedFilter {
            case .all: matchesCategory = true
            case .category(let c): matchesCategory = item.category == c
            }
            return matchesQuery && matchesCategory
        }
    }
    
    private var groupedItems: [(category: ItemCategory, items: [ItemModel])] {
        let groups = Dictionary(grouping: filteredItems, by: { $0.category })
        return ItemCategory.allCases.compactMap { cat in
            guard let list = groups[cat], !list.isEmpty else { return nil }
            return (cat, list)
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Title
            Text("Creature Database")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 55.fitH + 10)
                .padding(.bottom, 16)
            
            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.5))
                
                TextField(
                    "",
                    text: $searchText,
                    prompt: Text("Search creatures...")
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
                    .fill(fieldBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
            
            // Category filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(CategoryFilter.allCases, id: \.self) { filter in
                        filterChip(filter)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 16)
            
            // Content
            if items.isEmpty {
                emptyState
            } else if filteredItems.isEmpty {
                noResultsState
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(groupedItems, id: \.category) { group in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(group.category.title)
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(oceanAccent)
                                    Spacer()
                                    // Add button only on first section
                                    if group.category == groupedItems.first?.category {
                                        addButton
                                    }
                                }
                                
                                ForEach(group.items) { item in
                                    creatureCard(item)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 120)
                }
            }
        }
        .hideKeyboardOnTap()
        .bg()
        .sheet(isPresented: $showAddSheet) {
            AddCreatureView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: - Filter Chip
    
    private func filterChip(_ filter: CategoryFilter) -> some View {
        let isSelected = selectedFilter == filter
        return Button {
            selectedFilter = filter
        } label: {
            Text(filter.title)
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
    
    // MARK: - Add Button
    
    private var addButton: some View {
        Button {
            showAddSheet = true
        } label: {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [oceanAccent.opacity(0.6), oceanAccent.opacity(0.1), Color.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 26
                        )
                    )
                    .frame(width: 52, height: 52)
                    .blur(radius: 4)
                
                Circle()
                    .fill(oceanAccent)
                    .frame(width: 32, height: 32)
                
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.black.opacity(0.85))
            }
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Creature Card
    
    private func creatureCard(_ item: ItemModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(item.category.emoji)
                    .font(.system(size: 18))
                Text(item.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            
            if !item.subtitle.isEmpty {
                Text(item.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .lineSpacing(2)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
    
    // MARK: - Empty States
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "fish")
                .font(.system(size: 50))
                .foregroundColor(.white.opacity(0.3))
            Text("No creatures yet")
                .font(.headline)
                .foregroundColor(.white.opacity(0.6))
            Text("Tap + to add your first creature")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.4))
            
            addButton
                .padding(.top, 10)
            
            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
    private var noResultsState: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 60)
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.3))
            Text("No results found")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.5))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Add Creature View

struct AddCreatureView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var title: String = ""
    @State private var subtitle: String = ""
    @State private var category: ItemCategory = .fish
    
    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Text("New Creature")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                .padding(.bottom, 24)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Name field
                    fieldGroup(label: "Name") {
                        TextField(
                            "",
                            text: $title,
                            prompt: Text("e.g., Clownfish").foregroundColor(.white.opacity(0.4))
                        )
                        .foregroundColor(.white)
                        .autocorrectionDisabled()
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(fieldBackground)
                        )
                    }
                    
                    // Description field
                    fieldGroup(label: "Description") {
                        TextEditor(text: $subtitle)
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .frame(height: 120)
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(fieldBackground)
                            )
                            .overlay(alignment: .topLeading) {
                                if subtitle.isEmpty {
                                    Text("Habitat, fun facts, behavior...")
                                        .foregroundColor(.white.opacity(0.4))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 18)
                                        .allowsHitTesting(false)
                                }
                            }
                    }
                    
                    // Category
                    fieldGroup(label: "Category") {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ], spacing: 10) {
                            ForEach(ItemCategory.allCases, id: \.self) { cat in
                                categoryCard(cat)
                            }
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
            
            // Buttons
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Text("Cancel")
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
                    save()
                } label: {
                    Text("Save")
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
                .disabled(!canSave)
                .opacity(canSave ? 1 : 0.5)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        .hideKeyboardOnTap()
        .bg()
    }
    
    private func fieldGroup<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.85))
            content()
        }
    }
    
    private func categoryCard(_ cat: ItemCategory) -> some View {
        let isSelected = category == cat
        return Button {
            category = cat
        } label: {
            VStack(spacing: 6) {
                Text(cat.emoji)
                    .font(.system(size: 22))
                Text(cat.title)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white : .white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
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
    
    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        let trimmedSubtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTitle.isEmpty else { return }
        
        let item = ItemModel(
            title: trimmedTitle,
            subtitle: trimmedSubtitle,
            category: category
        )
        modelContext.insert(item)
        dismiss()
    }
}
