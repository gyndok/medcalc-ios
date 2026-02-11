import Foundation
import SwiftData

@Model
class Calculator {
    var id: UUID
    var name: String
    var description: String
    var category: String
    var isFavorite: Bool
    var lastUsed: Date
    
    init(id: UUID = UUID(), name: String, description: String, category: String, isFavorite: Bool = false, lastUsed: Date = Date()) {
        self.id = id
        self.name = name
        self.description = description
        self.category = category
        self.isFavorite = isFavorite
        self.lastUsed = lastUsed
    }
}