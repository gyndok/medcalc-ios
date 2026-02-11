import Foundation
import SwiftData

@Model
final class CalculationRecord {
    var id: UUID
    var calculatorID: String
    var calculatorName: String
    var timestamp: Date
    var inputsSummary: String
    var resultSummary: String
    var riskRaw: String
    var note: String

    init(
        id: UUID = UUID(),
        calculatorID: String,
        calculatorName: String,
        timestamp: Date = .now,
        inputsSummary: String,
        resultSummary: String,
        riskRaw: String = "",
        note: String = ""
    ) {
        self.id = id
        self.calculatorID = calculatorID
        self.calculatorName = calculatorName
        self.timestamp = timestamp
        self.inputsSummary = inputsSummary
        self.resultSummary = resultSummary
        self.riskRaw = riskRaw
        self.note = note
    }
}
