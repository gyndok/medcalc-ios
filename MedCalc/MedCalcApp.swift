import SwiftUI
import SwiftData

@main
struct MedCalcApp: App {
    let container: ModelContainer
    
    init() {
        do {
            container = try ModelContainer(for: Calculator.self)
            // Seed with predefined calculators if empty
            let context = container.mainContext
            let descriptor = FetchDescriptor<Calculator>()
            let count = try context.fetchCount(descriptor)
            if count == 0 {
                for calculator in CalculatorRepository.getPredefinedCalculators() {
                    context.insert(calculator)
                }
                try context.save()
            }
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}