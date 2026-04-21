import SwiftData
import Foundation

@Model
class ItemModel {
    var id = UUID()
    
    var title: String
    var subtitle: String
    var category: ItemCategory
    
    init(id: UUID = UUID(), title: String, subtitle: String, category: ItemCategory) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.category = category
    }
}

enum ItemCategory: String, CaseIterable, Codable {
    case fish, mammals, reptiles, invertebrates, rays
}
