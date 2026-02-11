import SwiftUI

enum AppTheme {
    static let brandPrimary = Color(red: 0.07, green: 0.55, blue: 0.82)
    static let brandAccent = Color(red: 0.06, green: 0.73, blue: 0.67)
    static let surface = Color(red: 0.10, green: 0.13, blue: 0.19)
    static let surfaceSoft = Color(red: 0.14, green: 0.17, blue: 0.24)
    static let backgroundTop = Color(red: 0.04, green: 0.06, blue: 0.10)
    static let backgroundBottom = Color(red: 0.07, green: 0.09, blue: 0.15)
    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0.74, green: 0.79, blue: 0.87)

    static let low = Color(red: 0.15, green: 0.68, blue: 0.38)
    static let moderate = Color(red: 0.95, green: 0.77, blue: 0.06)
    static let high = Color(red: 0.90, green: 0.49, blue: 0.13)
    static let critical = Color(red: 0.91, green: 0.30, blue: 0.24)

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func riskColor(_ risk: RiskLevel?) -> Color {
        switch risk {
        case .low: return low
        case .moderate: return moderate
        case .high: return high
        case .critical: return critical
        case nil: return brandPrimary
        }
    }

    static func riskSymbol(_ risk: RiskLevel?) -> String {
        switch risk {
        case .low: return "checkmark.shield.fill"
        case .moderate: return "exclamationmark.shield.fill"
        case .high: return "exclamationmark.triangle.fill"
        case .critical: return "cross.case.fill"
        case nil: return "waveform.path.ecg"
        }
    }

    static func categoryColor(_ category: CalculatorCategory) -> Color {
        switch category {
        case .cardiovascular: return Color(red: 0.81, green: 0.22, blue: 0.26)
        case .renal: return Color(red: 0.04, green: 0.65, blue: 0.71)
        case .pulmonary: return Color(red: 0.20, green: 0.67, blue: 0.92)
        case .gastroenterology: return Color(red: 0.89, green: 0.50, blue: 0.20)
        case .endocrine: return Color(red: 0.68, green: 0.43, blue: 0.90)
        case .obgyn: return Color(red: 0.95, green: 0.39, blue: 0.54)
        case .general: return Color(red: 0.43, green: 0.56, blue: 0.77)
        }
    }

    static func categorySymbol(_ category: CalculatorCategory) -> String {
        switch category {
        case .cardiovascular: return "heart.fill"
        case .renal: return "drop.fill"
        case .pulmonary: return "lungs.fill"
        case .gastroenterology: return "cross.vial.fill"
        case .endocrine: return "bolt.heart.fill"
        case .obgyn: return "figure.2.and.child.holdinghands"
        case .general: return "stethoscope"
        }
    }
}
