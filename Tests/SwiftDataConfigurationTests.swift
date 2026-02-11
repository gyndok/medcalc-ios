import XCTest
import SwiftData
@testable import MedCalc

final class SwiftDataConfigurationTests: XCTestCase {
    
    @available(macOS 14.0, *)
    func testModelContainerConfiguration() throws {
        // Test that ModelContainer can be created with Calculator schema
        let container = try ModelContainer(for: Calculator.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        
        // Verify container is not nil
        XCTAssertNotNil(container)
        
        // Verify we can insert and fetch a Calculator
        let context = container.mainContext
        let calculator = Calculator(name: "Test Calculator", calculatorDescription: "Test Description", category: "Test")
        
        context.insert(calculator)
        
        let descriptor = FetchDescriptor<Calculator>()
        let calculators = try context.fetch(descriptor)
        
        XCTAssertEqual(calculators.count, 1)
        XCTAssertEqual(calculators.first?.name, "Test Calculator")
    }
    
    func testCalculatorModelProperties() {
        // Test that Calculator model has required properties
        let calculator = Calculator(name: "BMI Calculator", calculatorDescription: "Body Mass Index", category: "Health")
        
        XCTAssertNotNil(calculator.id)
        XCTAssertEqual(calculator.name, "BMI Calculator")
        XCTAssertEqual(calculator.calculatorDescription, "Body Mass Index")
        XCTAssertEqual(calculator.category, "Health")
        XCTAssertFalse(calculator.isFavorite)
        XCTAssertNotNil(calculator.lastUsed)
    }
    
    @available(macOS 14.0, *)
    func testModelContainerInApp() {
        // Test that the App struct properly initializes ModelContainer
        // This is more of an integration test
        let app = MedCalcApp()
        
        // The container should be initialized
        XCTAssertNotNil(app.container)
        
        // The container should have the Calculator model in its schema
        let schema = app.container.schema
        let calculatorEntity = schema.entities.first { $0.name == "Calculator" }
        XCTAssertNotNil(calculatorEntity)
    }
    
    func testAppBuildsWithSwiftData() {
        // This test verifies that the app compiles with SwiftData imports
        // If we get here without compilation errors, the test passes
        XCTAssertTrue(true, "App should compile with SwiftData imports")
    }
}