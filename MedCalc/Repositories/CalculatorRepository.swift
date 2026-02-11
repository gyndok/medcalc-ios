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
            Calculator(name: "BMI Calculator", description: "Body Mass Index calculator", category: "Anthropometrics"),
            Calculator(name: "Ideal Body Weight", description: "Calculate ideal body weight", category: "Anthropometrics"),
            Calculator(name: "Body Surface Area", description: "Calculate BSA", category: "Anthropometrics"),
            Calculator(name: "Creatinine Clearance", description: "Calculate CrCl", category: "Renal"),
            Calculator(name: "GFR", description: "Glomerular Filtration Rate", category: "Renal"),
            Calculator(name: "Anion Gap", description: "Calculate anion gap", category: "Metabolic"),
            Calculator(name: "Osmolar Gap", description: "Calculate osmolar gap", category: "Metabolic"),
            Calculator(name: "Corrected Calcium", description: "Adjust calcium for albumin", category: "Metabolic"),
            Calculator(name: "QTc", description: "Corrected QT interval", category: "Cardiac"),
            Calculator(name: "CHADS2 Score", description: "Stroke risk in AF", category: "Cardiac"),
            Calculator(name: "CHA2DS2-VASc", description: "Stroke risk in AF", category: "Cardiac"),
            Calculator(name: "HAS-BLED", description: "Bleeding risk", category: "Cardiac"),
            Calculator(name: "APGAR Score", description: "Newborn assessment", category: "Pediatrics"),
            Calculator(name: "Pediatric Dose", description: "Calculate pediatric doses", category: "Pediatrics"),
            Calculator(name: "Parkland Formula", description: "Burn resuscitation", category: "Trauma"),
            Calculator(name: "Glasgow Coma Scale", description: "Neurological assessment", category: "Neurology"),
            Calculator(name: "NIH Stroke Scale", description: "Stroke severity", category: "Neurology"),
            Calculator(name: "CURB-65", description: "Pneumonia severity", category: "Pulmonary"),
            Calculator(name: "PERC Rule", description: "PE rule-out criteria", category: "Pulmonary"),
            Calculator(name: "Wells Criteria", description: "PE probability", category: "Pulmonary"),
            Calculator(name: "Child-Pugh Score", description: "Liver disease severity", category: "Hepatology"),
            Calculator(name: "MELD Score", description: "Liver disease severity", category: "Hepatology"),
            Calculator(name: "Ranson Criteria", description: "Pancreatitis prognosis", category: "Gastroenterology"),
            Calculator(name: "Alvarado Score", description: "Appendicitis probability", category: "Surgery"),
            Calculator(name: "TIMI Score", description: "ACS risk stratification", category: "Cardiac"),
            Calculator(name: "GRACE Score", description: "ACS mortality risk", category: "Cardiac"),
            Calculator(name: "HEART Score", description: "Chest pain risk", category: "Cardiac"),
            Calculator(name: "SIRS Criteria", description: "Systemic inflammation", category: "Critical Care"),
            Calculator(name: "SOFA Score", description: "Organ failure assessment", category: "Critical Care"),
            Calculator(name: "qSOFA", description: "Quick SOFA", category: "Critical Care")
        ]
    }
}