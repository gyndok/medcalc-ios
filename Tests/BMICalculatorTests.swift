import XCTest
@testable import MedCalc

final class BMICalculatorTests: XCTestCase {
    func testBMICalculation() {
        let calculator = BMICalculator(weight: 70, height: 1.75)
        XCTAssertEqual(calculator.bmi, 70 / (1.75 * 1.75), accuracy: 0.01)
    }
    
    func testBMICategories() {
        // Underweight
        var bmi = BMICalculator(weight: 50, height: 1.75)
        XCTAssertEqual(bmi.category, "Underweight")
        
        // Normal weight
        bmi = BMICalculator(weight: 70, height: 1.75)
        XCTAssertEqual(bmi.category, "Normal weight")
        
        // Overweight
        bmi = BMICalculator(weight: 80, height: 1.75)
        XCTAssertEqual(bmi.category, "Overweight")
        
        // Obese
        bmi = BMICalculator(weight: 100, height: 1.75)
        XCTAssertEqual(bmi.category, "Obese")
    }
    
    func testZeroHeight() {
        let bmi = BMICalculator(weight: 70, height: 0)
        XCTAssertEqual(bmi.bmi, 0)
    }
}