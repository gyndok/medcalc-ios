import Foundation

enum CalculatorCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case cardiovascular = "Cardiovascular"
    case renal = "Renal / Electrolytes"
    case pulmonary = "Pulmonary"
    case gastroenterology = "Gastroenterology"
    case endocrine = "Endocrine / Metabolic"
    case obgyn = "OBGYN Specialty"
    case general = "General / Utility"

    var id: String { rawValue }
}

enum RiskLevel: String, Codable, Equatable, Sendable {
    case low
    case moderate
    case high
    case critical

    var title: String {
        switch self {
        case .low: return "Low"
        case .moderate: return "Moderate"
        case .high: return "High"
        case .critical: return "Critical"
        }
    }
}

enum InputType: String, Codable, Sendable {
    case decimal
    case integer
    case date
}

struct CalculatorInputField: Identifiable, Codable, Sendable {
    let id: String
    let label: String
    let unit: String?
    let type: InputType
    let placeholder: String
}

struct CalculationOutput: Codable, Sendable {
    let value: String
    let risk: RiskLevel?
    let interpretation: String
    let citation: String
}

enum CalculationError: LocalizedError, Sendable {
    case missing(String)
    case invalid(String)

    var errorDescription: String? {
        switch self {
        case .missing(let text): return "Missing input: \(text)"
        case .invalid(let text): return "Invalid input: \(text)"
        }
    }
}

protocol ClinicalCalculator {
    var id: String { get }
    var name: String { get }
    var category: CalculatorCategory { get }
    var description: String { get }
    var citation: String { get }
    var fields: [CalculatorInputField] { get }
    var isImplemented: Bool { get }
    func calculate(values: [String: String], dates: [String: Date]) throws -> CalculationOutput
}
