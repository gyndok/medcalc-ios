import Foundation
import SwiftData

class CalculatorRepository {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllCalculators() throws -> [Calculator] {
        let descriptor = FetchDescriptor<Calculator>(sortBy: [SortDescriptor(\.name)])
        return try modelContext.fetch(descriptor)
    }
    
    func saveCalculator(_ calculator: Calculator) {
        modelContext.insert(calculator)
    }
    
    func deleteCalculator(_ calculator: Calculator) {
        modelContext.delete(calculator)
    }
    
    // Static method to get predefined calculators
    static func getPredefinedCalculators() -> [Calculator] {
        return [
            Calculator(name: "BMI Calculator", calculatorDescription: "Body Mass Index calculator", category: "Anthropometrics"),
            Calculator(name: "Ideal Body Weight", calculatorDescription: "Calculate ideal body weight", category: "Anthropometrics"),
            Calculator(name: "Body Surface Area", calculatorDescription: "Calculate BSA", category: "Anthropometrics"),
            Calculator(name: "Creatinine Clearance", calculatorDescription: "Calculate CrCl", category: "Renal"),
            Calculator(name: "GFR", calculatorDescription: "Glomerular Filtration Rate", category: "Renal"),
            Calculator(name: "Anion Gap", calculatorDescription: "Calculate anion gap", category: "Metabolic"),
            Calculator(name: "Osmolar Gap", calculatorDescription: "Calculate osmolar gap", category: "Metabolic"),
            Calculator(name: "Corrected Calcium", calculatorDescription: "Adjust calcium for albumin", category: "Metabolic"),
            Calculator(name: "QTc", calculatorDescription: "Corrected QT interval", category: "Cardiac"),
            Calculator(name: "CHADS2 Score", calculatorDescription: "Stroke risk in AF", category: "Cardiac"),
            Calculator(name: "CHA2DS2-VASc", calculatorDescription: "Stroke risk in AF", category: "Cardiac"),
            Calculator(name: "HAS-BLED", calculatorDescription: "Bleeding risk", category: "Cardiac"),
            Calculator(name: "APGAR Score", calculatorDescription: "Newborn assessment", category: "Pediatrics"),
            Calculator(name: "Pediatric Dose", calculatorDescription: "Calculate pediatric doses", category: "Pediatrics"),
            Calculator(name: "Parkland Formula", calculatorDescription: "Burn resuscitation", category: "Trauma"),
            Calculator(name: "Glasgow Coma Scale", calculatorDescription: "Neurological assessment", category: "Neurology"),
            Calculator(name: "NIH Stroke Scale", calculatorDescription: "Stroke severity", category: "Neurology"),
            Calculator(name: "CURB-65", calculatorDescription: "Pneumonia severity", category: "Pulmonary"),
            Calculator(name: "PERC Rule", calculatorDescription: "PE rule-out criteria", category: "Pulmonary"),
            Calculator(name: "Wells Criteria", calculatorDescription: "PE probability", category: "Pulmonary"),
            Calculator(name: "Child-Pugh Score", calculatorDescription: "Liver disease severity", category: "Hepatology"),
            Calculator(name: "MELD Score", calculatorDescription: "Liver disease severity", category: "Hepatology"),
            Calculator(name: "Ranson Criteria", calculatorDescription: "Pancreatitis prognosis", category: "Gastroenterology"),
            Calculator(name: "Alvarado Score", calculatorDescription: "Appendicitis probability", category: "Surgery"),
            Calculator(name: "TIMI Score", calculatorDescription: "ACS risk stratification", category: "Cardiac"),
            Calculator(name: "GRACE Score", calculatorDescription: "ACS mortality risk", category: "Cardiac"),
            Calculator(name: "HEART Score", calculatorDescription: "Chest pain risk", category: "Cardiac"),
            Calculator(name: "SIRS Criteria", calculatorDescription: "Systemic inflammation", category: "Critical Care"),
            Calculator(name: "SOFA Score", calculatorDescription: "Organ failure assessment", category: "Critical Care"),
            Calculator(name: "qSOFA", calculatorDescription: "Quick SOFA", category: "Critical Care")
        ]
    }
}