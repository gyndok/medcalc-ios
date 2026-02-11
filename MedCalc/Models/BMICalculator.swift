import Foundation

struct BMICalculator {
    var weight: Double // in kg
    var height: Double // in meters
    
    var bmi: Double {
        guard height > 0 else { return 0 }
        return weight / (height * height)
    }
    
    var category: String {
        switch bmi {
        case ..<18.5:
            return "Underweight"
        case 18.5..<25:
            return "Normal weight"
        case 25..<30:
            return "Overweight"
        default:
            return "Obese"
        }
    }
    
    static func calculate(weight: Double, height: Double) -> BMICalculator {
        return BMICalculator(weight: weight, height: height)
    }
}