import Foundation
import SwiftData

@Model
class Calculator {
    var id: UUID
    var name: String
    var calculatorDescription: String
    var category: String
    var isFavorite: Bool
    var lastUsed: Date
    
    init(id: UUID = UUID(), name: String, calculatorDescription: String, category: String, isFavorite: Bool = false, lastUsed: Date = Date()) {
        self.id = id
        self.name = name
        self.calculatorDescription = calculatorDescription
        self.category = category
        self.isFavorite = isFavorite
        self.lastUsed = lastUsed
    }
}