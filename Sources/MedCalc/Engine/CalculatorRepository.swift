import Foundation

struct AnyCalculator: ClinicalCalculator, Sendable {
    let id: String
    let name: String
    let category: CalculatorCategory
    let description: String
    let citation: String
    let fields: [CalculatorInputField]
    let isImplemented: Bool
    private let compute: @Sendable ([String: String], [String: Date]) throws -> CalculationOutput

    init(
        id: String,
        name: String,
        category: CalculatorCategory,
        description: String,
        citation: String,
        fields: [CalculatorInputField],
        isImplemented: Bool = true,
        compute: @escaping @Sendable ([String: String], [String: Date]) throws -> CalculationOutput
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.description = description
        self.citation = citation
        self.fields = fields
        self.isImplemented = isImplemented
        self.compute = compute
    }

    func calculate(values: [String: String], dates: [String: Date]) throws -> CalculationOutput {
        try compute(values, dates)
    }
}

enum CalculatorRepository {
    static let calculators: [AnyCalculator] = {
        var list: [AnyCalculator] = [
            bmi,
            egfr,
            creatinineClearance,
            fena,
            anionGap,
            correctedSodium,
            correctedCalcium,
            aaGradient,
            curb65,
            meldNa,
            childPugh,
            fib4,
            idealBodyWeight,
            adjustedBodyWeight,
            bmr,
            estimatedDueDate,
            gestationalAge,
            bishopScore,
            vbac,
            estimatedFetalWeight,
            fetalGrowthPercentile,
            postpartumHemorrhageRisk,
            asccpManagement,
            romaScore,
            fraxSurrogate,
            capriniVTE,
            pcosRotterdam,
            freeAndrogenIndex,
            homaIR,
            magnesiumSulfateDosing,
            bhcgTrend,
            sofa,
            gcs,
            apgar,
            chads2vasc,
            heart,
            wellsPE,
            wellsDVT,
            revisedCardiacRisk,
            ascvd
        ]

        list.sort { lhs, rhs in
            if lhs.category == rhs.category {
                return lhs.name < rhs.name
            }
            return lhs.category.rawValue < rhs.category.rawValue
        }
        return list
    }()

    static func byID(_ id: String) -> AnyCalculator? {
        calculators.first(where: { $0.id == id })
    }
}

private func requiredDecimal(_ key: String, _ values: [String: String]) throws -> Double {
    guard let raw = values[key], !raw.trimmingCharacters(in: .whitespaces).isEmpty else {
        throw CalculationError.missing(key)
    }
    guard let value = Double(raw) else {
        throw CalculationError.invalid(key)
    }
    return value
}

private func requiredInt(_ key: String, _ values: [String: String]) throws -> Int {
    guard let raw = values[key], !raw.trimmingCharacters(in: .whitespaces).isEmpty else {
        throw CalculationError.missing(key)
    }
    guard let value = Int(raw) else {
        throw CalculationError.invalid(key)
    }
    return value
}

private func requiredFlag(_ key: String, _ values: [String: String]) throws -> Bool {
    let value = try requiredInt(key, values)
    guard value == 0 || value == 1 else {
        throw CalculationError.invalid(key)
    }
    return value == 1
}

private func round(_ value: Double, places: Int = 1) -> Double {
    let divisor = pow(10.0, Double(places))
    return (value * divisor).rounded() / divisor
}

private enum FormulaConstants {
    // Unit conversion
    static let poundsToKilograms = 0.45359237
    static let inchesToMeters = 0.0254

    // CKD-EPI 2021 (race-free)
    static let ckdEpiMultiplier = 142.0
    static let ckdEpiFemaleK = 0.7
    static let ckdEpiMaleK = 0.9
    static let ckdEpiFemaleAlpha = -0.241
    static let ckdEpiMaleAlpha = -0.302
    static let ckdEpiMaxExponent = -1.200
    static let ckdEpiAgeBase = 0.9938
    static let ckdEpiFemaleFactor = 1.012

    // Cockcroft-Gault
    static let cockcroftAgeBase = 140.0
    static let cockcroftDenominatorFactor = 72.0
    static let cockcroftFemaleFactor = 0.85

    // MELD-Na (Kim 2008)
    static let meldLnBilirubinCoeff = 3.78
    static let meldLnINRCoeff = 11.2
    static let meldLnCreatinineCoeff = 9.57
    static let meldIntercept = 6.43
    static let meldNaCoeffA = 1.32
    static let meldNaCoeffB = 0.033

    // Hadlock AC+FL variant used in this MVP
    static let hadlockIntercept = 1.304
    static let hadlockAcCoeff = 0.05281
    static let hadlockFlCoeff = 0.1938
    static let hadlockAcFlCoeff = -0.004
}

private let chads2vasc = AnyCalculator(
    id: "chads2vasc",
    name: "CHA₂DS₂-VASc Score",
    category: .cardiovascular,
    description: "Stroke risk stratification in atrial fibrillation",
    citation: "Lip et al., Chest 2010",
    fields: [
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "72"),
        .init(id: "sexFemale", label: "Female sex (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "chf", label: "Heart failure (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "htn", label: "Hypertension (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "dm", label: "Diabetes (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "stroke", label: "Stroke/TIA/thromboembolism (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "vascular", label: "Vascular disease (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let age = try requiredInt("age", values)
    let female = try requiredFlag("sexFemale", values)
    let chf = try requiredFlag("chf", values)
    let htn = try requiredFlag("htn", values)
    let dm = try requiredFlag("dm", values)
    let stroke = try requiredFlag("stroke", values)
    let vascular = try requiredFlag("vascular", values)

    var score = 0
    if age >= 75 { score += 2 }
    else if age >= 65 { score += 1 }
    if female { score += 1 }
    if chf { score += 1 }
    if htn { score += 1 }
    if dm { score += 1 }
    if stroke { score += 2 }
    if vascular { score += 1 }

    let risk: RiskLevel
    let interpretation: String
    switch score {
    case 0:
        risk = .low
        interpretation = "Very low annual stroke risk."
    case 1:
        risk = .moderate
        interpretation = "Low-moderate risk; individualize antithrombotic strategy."
    case 2...3:
        risk = .high
        interpretation = "Moderate-high risk; anticoagulation is often considered."
    default:
        risk = .critical
        interpretation = "High annual stroke risk; anticoagulation usually indicated unless contraindicated."
    }

    return CalculationOutput(
        value: "Score \(score)",
        risk: risk,
        interpretation: interpretation,
        citation: "CHA2DS2-VASc"
    )
}

private let heart = AnyCalculator(
    id: "heart",
    name: "HEART Score",
    category: .cardiovascular,
    description: "Chest pain risk stratification",
    citation: "Six et al., Netherlands Heart Journal 2008",
    fields: [
        .init(id: "history", label: "History score", unit: "0-2", type: .integer, placeholder: "1"),
        .init(id: "ecg", label: "ECG score", unit: "0-2", type: .integer, placeholder: "1"),
        .init(id: "age", label: "Age score", unit: "0-2", type: .integer, placeholder: "1"),
        .init(id: "risk", label: "Risk factor score", unit: "0-2", type: .integer, placeholder: "1"),
        .init(id: "troponin", label: "Troponin score", unit: "0-2", type: .integer, placeholder: "0")
    ]
) { values, _ in
    let components = ["history", "ecg", "age", "risk", "troponin"]
    let score = try components.reduce(0) { sum, key in
        let value = try requiredInt(key, values)
        guard (0...2).contains(value) else { throw CalculationError.invalid(key) }
        return sum + value
    }

    let risk: RiskLevel
    let interpretation: String
    switch score {
    case 0...3:
        risk = .low
        interpretation = "Low risk for major adverse cardiac events."
    case 4...6:
        risk = .high
        interpretation = "Intermediate risk; observation and further testing are often needed."
    default:
        risk = .critical
        interpretation = "High risk for major adverse cardiac events."
    }

    return CalculationOutput(
        value: "Score \(score)/10",
        risk: risk,
        interpretation: interpretation,
        citation: "HEART"
    )
}

private let wellsPE = AnyCalculator(
    id: "wells_pe",
    name: "Wells Score for PE",
    category: .cardiovascular,
    description: "Pulmonary embolism pre-test probability",
    citation: "Wells et al., Thrombosis and Haemostasis 2000",
    fields: [
        .init(id: "dvtSigns", label: "Clinical DVT signs (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "peLikely", label: "PE more likely than alternatives (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "hrGt100", label: "Heart rate >100 (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "immobilization", label: "Immobilization/surgery recent (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "priorVTE", label: "Prior DVT/PE (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "hemoptysis", label: "Hemoptysis (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "malignancy", label: "Active malignancy (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let dvtSigns = try requiredFlag("dvtSigns", values)
    let peLikely = try requiredFlag("peLikely", values)
    let hrGt100 = try requiredFlag("hrGt100", values)
    let immobilization = try requiredFlag("immobilization", values)
    let priorVTE = try requiredFlag("priorVTE", values)
    let hemoptysis = try requiredFlag("hemoptysis", values)
    let malignancy = try requiredFlag("malignancy", values)

    var score = 0.0
    if dvtSigns { score += 3.0 }
    if peLikely { score += 3.0 }
    if hrGt100 { score += 1.5 }
    if immobilization { score += 1.5 }
    if priorVTE { score += 1.5 }
    if hemoptysis { score += 1.0 }
    if malignancy { score += 1.0 }

    let risk: RiskLevel
    let interpretation: String
    if score <= 4 {
        risk = .moderate
        interpretation = "PE unlikely in two-tier model; consider D-dimer strategy if appropriate."
    } else if score <= 6 {
        risk = .high
        interpretation = "PE likely; proceed with diagnostic imaging pathway."
    } else {
        risk = .critical
        interpretation = "High pretest probability for PE."
    }

    return CalculationOutput(
        value: "Score \(round(score))",
        risk: risk,
        interpretation: interpretation,
        citation: "Wells PE"
    )
}

private let wellsDVT = AnyCalculator(
    id: "wells_dvt",
    name: "Wells Score for DVT",
    category: .cardiovascular,
    description: "Deep vein thrombosis pre-test probability",
    citation: "Wells et al., 2000",
    fields: [
        .init(id: "activeCancer", label: "Active cancer (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "paralysis", label: "Paralysis/immobilization lower limb (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "bedridden", label: "Bedridden/recent surgery (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "tenderness", label: "Localized tenderness (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "entireLeg", label: "Entire leg swollen (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "calfSwelling", label: "Calf swelling >3cm (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "pittingEdema", label: "Pitting edema symptomatic leg (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "collateralVeins", label: "Collateral superficial veins (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "priorDVT", label: "Prior documented DVT (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "alternativeLikely", label: "Alternative diagnosis at least as likely (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let pluses = [
        "activeCancer", "paralysis", "bedridden", "tenderness", "entireLeg",
        "calfSwelling", "pittingEdema", "collateralVeins", "priorDVT"
    ]
    var score = 0
    for key in pluses where try requiredFlag(key, values) {
        score += 1
    }
    if try requiredFlag("alternativeLikely", values) {
        score -= 2
    }

    let risk: RiskLevel
    let interpretation: String
    if score <= 0 {
        risk = .low
        interpretation = "Low probability for DVT."
    } else if score <= 2 {
        risk = .high
        interpretation = "Moderate probability for DVT."
    } else {
        risk = .critical
        interpretation = "High probability for DVT."
    }

    return CalculationOutput(
        value: "Score \(score)",
        risk: risk,
        interpretation: interpretation,
        citation: "Wells DVT"
    )
}

private let revisedCardiacRisk = AnyCalculator(
    id: "rcri",
    name: "Revised Cardiac Risk Index",
    category: .cardiovascular,
    description: "Perioperative cardiac risk (Lee score)",
    citation: "Lee et al.",
    fields: [
        .init(id: "highRiskSurgery", label: "High-risk surgery (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "ischemicHeartDisease", label: "Ischemic heart disease (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "chf", label: "CHF history (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "cerebrovascular", label: "Cerebrovascular disease (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "insulin", label: "Insulin-treated diabetes (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "creatinineGt2", label: "Creatinine >2.0 mg/dL (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let keys = ["highRiskSurgery", "ischemicHeartDisease", "chf", "cerebrovascular", "insulin", "creatinineGt2"]
    var score = 0
    for key in keys where try requiredFlag(key, values) {
        score += 1
    }

    let risk: RiskLevel
    let interpretation: String
    switch score {
    case 0:
        risk = .low
        interpretation = "Class I risk."
    case 1:
        risk = .moderate
        interpretation = "Class II risk."
    case 2:
        risk = .high
        interpretation = "Class III risk."
    default:
        risk = .critical
        interpretation = "Class IV risk."
    }

    return CalculationOutput(
        value: "Score \(score)/6",
        risk: risk,
        interpretation: interpretation,
        citation: "RCRI"
    )
}

private let ascvd = AnyCalculator(
    id: "ascvd",
    name: "ASCVD Risk Calculator",
    category: .cardiovascular,
    description: "10-year cardiovascular risk estimate",
    citation: "Pooled Cohort Equations (prototype simplification)",
    fields: [
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "55"),
        .init(id: "female", label: "Female sex (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "smoker", label: "Current smoker (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "diabetes", label: "Diabetes (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "sbp", label: "Systolic BP", unit: "mmHg", type: .decimal, placeholder: "130"),
        .init(id: "bpTx", label: "On BP treatment (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "totalChol", label: "Total cholesterol", unit: "mg/dL", type: .decimal, placeholder: "200"),
        .init(id: "hdl", label: "HDL", unit: "mg/dL", type: .decimal, placeholder: "48")
    ]
) { values, _ in
    let age = Double(try requiredInt("age", values))
    let female = try requiredFlag("female", values)
    let smoker = try requiredFlag("smoker", values)
    let diabetes = try requiredFlag("diabetes", values)
    let sbp = try requiredDecimal("sbp", values)
    let bpTx = try requiredFlag("bpTx", values)
    let totalChol = try requiredDecimal("totalChol", values)
    let hdl = try requiredDecimal("hdl", values)

    guard (40...79).contains(age), sbp > 0, totalChol > 0, hdl > 0 else {
        throw CalculationError.invalid("age/sbp/totalChol/hdl")
    }

    var score = 0.0
    score += (age - 40) * 0.18
    score += (sbp - 120) * 0.04
    score += (totalChol - 170) * 0.02
    score -= (hdl - 50) * 0.03
    if smoker { score += 2.5 }
    if diabetes { score += 2.8 }
    if bpTx { score += 1.0 }
    if female { score -= 1.5 }

    let tenYearRisk = max(1.0, min(40.0, round(score + 5.0, places: 1)))

    let risk: RiskLevel
    let interpretation: String
    if tenYearRisk < 5 {
        risk = .low
        interpretation = "Low estimated 10-year ASCVD risk."
    } else if tenYearRisk < 7.5 {
        risk = .moderate
        interpretation = "Borderline estimated risk."
    } else if tenYearRisk < 20 {
        risk = .high
        interpretation = "Intermediate estimated risk."
    } else {
        risk = .critical
        interpretation = "High estimated risk."
    }

    return CalculationOutput(
        value: "\(tenYearRisk)% (10-year)",
        risk: risk,
        interpretation: interpretation,
        citation: "ASCVD prototype model for MVP"
    )
}

private let egfr = AnyCalculator(
    id: "egfr_ckd_epi_2021",
    name: "eGFR (CKD-EPI 2021)",
    category: .renal,
    description: "Race-free CKD-EPI 2021 equation",
    citation: "Inker et al., NEJM 2021",
    fields: [
        .init(id: "scr", label: "Serum creatinine", unit: "mg/dL", type: .decimal, placeholder: "1.2"),
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "52"),
        .init(id: "isFemale", label: "Female sex (1=yes, 0=no)", unit: nil, type: .integer, placeholder: "1")
    ]
) { values, _ in
    let scr = try requiredDecimal("scr", values)
    let age = try requiredDecimal("age", values)
    let isFemale = try requiredFlag("isFemale", values)
    guard scr > 0, age > 0 else { throw CalculationError.invalid("scr/age") }

    let k = isFemale ? FormulaConstants.ckdEpiFemaleK : FormulaConstants.ckdEpiMaleK
    let alpha = isFemale ? FormulaConstants.ckdEpiFemaleAlpha : FormulaConstants.ckdEpiMaleAlpha
    let minTerm = pow(min(scr / k, 1), alpha)
    let maxTerm = pow(max(scr / k, 1), FormulaConstants.ckdEpiMaxExponent)
    var egfrValue = FormulaConstants.ckdEpiMultiplier * minTerm * maxTerm * pow(FormulaConstants.ckdEpiAgeBase, age)
    if isFemale {
        egfrValue *= FormulaConstants.ckdEpiFemaleFactor
    }

    let roundedValue = round(egfrValue)

    let risk: RiskLevel
    let interpretation: String
    switch roundedValue {
    case 90...:
        risk = .low
        interpretation = "G1 range if other kidney markers absent"
    case 60..<90:
        risk = .moderate
        interpretation = "G2 range"
    case 30..<60:
        risk = .high
        interpretation = "G3 range"
    default:
        risk = .critical
        interpretation = "G4-G5 range"
    }

    return CalculationOutput(
        value: "\(roundedValue) mL/min/1.73m²",
        risk: risk,
        interpretation: interpretation,
        citation: "CKD-EPI 2021 creatinine equation"
    )
}

private let creatinineClearance = AnyCalculator(
    id: "creatinine_clearance",
    name: "Creatinine Clearance",
    category: .renal,
    description: "Cockcroft-Gault equation for drug dosing",
    citation: "Cockcroft-Gault",
    fields: [
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "65"),
        .init(id: "weight", label: "Weight", unit: "kg", type: .decimal, placeholder: "75"),
        .init(id: "scr", label: "Serum creatinine", unit: "mg/dL", type: .decimal, placeholder: "1.3"),
        .init(id: "female", label: "Female sex (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let age = try requiredDecimal("age", values)
    let weight = try requiredDecimal("weight", values)
    let scr = try requiredDecimal("scr", values)
    let female = try requiredFlag("female", values)

    guard age > 0, weight > 0, scr > 0 else {
        throw CalculationError.invalid("age/weight/scr")
    }

    var crcl = ((FormulaConstants.cockcroftAgeBase - age) * weight) / (FormulaConstants.cockcroftDenominatorFactor * scr)
    if female { crcl *= FormulaConstants.cockcroftFemaleFactor }
    let value = round(crcl)

    let risk: RiskLevel
    let interpretation: String
    if value >= 60 {
        risk = .low
        interpretation = "Mild/no renal dose adjustment range."
    } else if value >= 30 {
        risk = .high
        interpretation = "Moderate impairment; many medications need adjustment."
    } else {
        risk = .critical
        interpretation = "Severe impairment; substantial dosing changes often required."
    }

    return CalculationOutput(
        value: "\(value) mL/min",
        risk: risk,
        interpretation: interpretation,
        citation: "Cockcroft-Gault"
    )
}

private let fena = AnyCalculator(
    id: "fena",
    name: "FENa",
    category: .renal,
    description: "Fractional excretion of sodium",
    citation: "Traditional FENa formula",
    fields: [
        .init(id: "urineNa", label: "Urine sodium", unit: "mEq/L", type: .decimal, placeholder: "20"),
        .init(id: "plasmaNa", label: "Plasma sodium", unit: "mEq/L", type: .decimal, placeholder: "140"),
        .init(id: "urineCr", label: "Urine creatinine", unit: "mg/dL", type: .decimal, placeholder: "100"),
        .init(id: "plasmaCr", label: "Plasma creatinine", unit: "mg/dL", type: .decimal, placeholder: "2.0")
    ]
) { values, _ in
    let uNa = try requiredDecimal("urineNa", values)
    let pNa = try requiredDecimal("plasmaNa", values)
    let uCr = try requiredDecimal("urineCr", values)
    let pCr = try requiredDecimal("plasmaCr", values)
    guard pNa > 0 && uCr > 0 else { throw CalculationError.invalid("plasmaNa/urineCr") }

    let percent = (uNa * pCr) / (pNa * uCr) * 100
    let value = round(percent)

    let risk: RiskLevel
    let interpretation: String
    if value < 1 {
        risk = .moderate
        interpretation = "Suggests pre-renal physiology"
    } else if value <= 2 {
        risk = .high
        interpretation = "Indeterminate range"
    } else {
        risk = .critical
        interpretation = "Suggests intrinsic renal injury"
    }

    return CalculationOutput(
        value: "\(value)%",
        risk: risk,
        interpretation: interpretation,
        citation: "FENa = (UNa*PCr)/(PNa*UCr)*100"
    )
}

private let anionGap = AnyCalculator(
    id: "anion_gap",
    name: "Anion Gap",
    category: .renal,
    description: "Metabolic acidosis differential",
    citation: "Traditional AG formula",
    fields: [
        .init(id: "sodium", label: "Sodium", unit: "mEq/L", type: .decimal, placeholder: "140"),
        .init(id: "chloride", label: "Chloride", unit: "mEq/L", type: .decimal, placeholder: "104"),
        .init(id: "bicarb", label: "Bicarbonate", unit: "mEq/L", type: .decimal, placeholder: "24")
    ]
) { values, _ in
    let sodium = try requiredDecimal("sodium", values)
    let chloride = try requiredDecimal("chloride", values)
    let bicarb = try requiredDecimal("bicarb", values)
    let ag = sodium - (chloride + bicarb)
    let value = round(ag)

    let risk: RiskLevel
    let interpretation: String
    if value < 8 {
        risk = .moderate
        interpretation = "Low anion gap"
    } else if value <= 12 {
        risk = .low
        interpretation = "Normal anion gap"
    } else if value <= 20 {
        risk = .high
        interpretation = "Elevated anion gap"
    } else {
        risk = .critical
        interpretation = "Markedly elevated anion gap"
    }

    return CalculationOutput(
        value: "\(value) mEq/L",
        risk: risk,
        interpretation: interpretation,
        citation: "AG = Na - (Cl + HCO3)"
    )
}

private let correctedSodium = AnyCalculator(
    id: "corrected_sodium",
    name: "Corrected Sodium",
    category: .renal,
    description: "Adjusted sodium for hyperglycemia",
    citation: "Katz correction",
    fields: [
        .init(id: "na", label: "Measured sodium", unit: "mEq/L", type: .decimal, placeholder: "128"),
        .init(id: "glucose", label: "Glucose", unit: "mg/dL", type: .decimal, placeholder: "400")
    ]
) { values, _ in
    let na = try requiredDecimal("na", values)
    let glucose = try requiredDecimal("glucose", values)
    let corrected = na + 1.6 * ((glucose - 100) / 100)
    let value = round(corrected)

    return CalculationOutput(
        value: "\(value) mEq/L",
        risk: value < 135 ? .high : .low,
        interpretation: value < 135 ? "Persistent hyponatremia after correction" : "Corrected sodium in normal range",
        citation: "Corrected Na = Na + 1.6*((glucose-100)/100)"
    )
}

private let correctedCalcium = AnyCalculator(
    id: "corrected_calcium",
    name: "Corrected Calcium",
    category: .renal,
    description: "Calcium adjusted for albumin",
    citation: "Common albumin correction formula",
    fields: [
        .init(id: "ca", label: "Measured calcium", unit: "mg/dL", type: .decimal, placeholder: "8.2"),
        .init(id: "albumin", label: "Albumin", unit: "g/dL", type: .decimal, placeholder: "2.8")
    ]
) { values, _ in
    let calcium = try requiredDecimal("ca", values)
    let albumin = try requiredDecimal("albumin", values)
    let corrected = calcium + 0.8 * (4.0 - albumin)
    let value = round(corrected)

    let risk: RiskLevel
    let interpretation: String
    if value < 8.5 {
        risk = .high
        interpretation = "Corrected hypocalcemia"
    } else if value <= 10.5 {
        risk = .low
        interpretation = "Corrected calcium in normal range"
    } else {
        risk = .high
        interpretation = "Corrected hypercalcemia"
    }

    return CalculationOutput(
        value: "\(value) mg/dL",
        risk: risk,
        interpretation: interpretation,
        citation: "Corrected Ca = Ca + 0.8*(4 - albumin)"
    )
}

private let aaGradient = AnyCalculator(
    id: "aa_gradient",
    name: "A-a Gradient",
    category: .pulmonary,
    description: "Alveolar-arterial oxygen gradient",
    citation: "Alveolar gas equation",
    fields: [
        .init(id: "fio2", label: "FiO2", unit: "%", type: .decimal, placeholder: "21"),
        .init(id: "paco2", label: "PaCO2", unit: "mmHg", type: .decimal, placeholder: "40"),
        .init(id: "pao2", label: "PaO2", unit: "mmHg", type: .decimal, placeholder: "90")
    ]
) { values, _ in
    let fio2Percent = try requiredDecimal("fio2", values)
    let paco2 = try requiredDecimal("paco2", values)
    let pao2 = try requiredDecimal("pao2", values)
    guard fio2Percent > 0 else { throw CalculationError.invalid("fio2") }

    let fio2 = fio2Percent / 100.0
    let pIO2 = fio2 * (760 - 47)
    let alveolarO2 = pIO2 - (paco2 / 0.8)
    let gradient = round(alveolarO2 - pao2)

    let risk: RiskLevel
    let interpretation: String
    if gradient <= 20 {
        risk = .low
        interpretation = "Normal or mildly elevated A-a gradient."
    } else if gradient <= 35 {
        risk = .moderate
        interpretation = "Mildly elevated gradient."
    } else if gradient <= 50 {
        risk = .high
        interpretation = "Moderately elevated gradient suggesting V/Q mismatch or shunt."
    } else {
        risk = .critical
        interpretation = "Markedly elevated gradient."
    }

    return CalculationOutput(
        value: "\(gradient) mmHg",
        risk: risk,
        interpretation: interpretation,
        citation: "A-a = [FiO2*(Patm-47) - PaCO2/0.8] - PaO2"
    )
}

private let curb65 = AnyCalculator(
    id: "curb65",
    name: "CURB-65",
    category: .pulmonary,
    description: "Pneumonia severity and disposition",
    citation: "CURB-65 original derivation",
    fields: [
        .init(id: "confusion", label: "Confusion (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "bun", label: "BUN", unit: "mg/dL", type: .decimal, placeholder: "18"),
        .init(id: "rr", label: "Respiratory rate", unit: "/min", type: .integer, placeholder: "22"),
        .init(id: "sbp", label: "Systolic BP", unit: "mmHg", type: .integer, placeholder: "118"),
        .init(id: "dbp", label: "Diastolic BP", unit: "mmHg", type: .integer, placeholder: "72"),
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "68")
    ]
) { values, _ in
    let confusion = try requiredFlag("confusion", values)
    let bun = try requiredDecimal("bun", values)
    let rr = try requiredInt("rr", values)
    let sbp = try requiredInt("sbp", values)
    let dbp = try requiredInt("dbp", values)
    let age = try requiredInt("age", values)

    var score = 0
    if confusion { score += 1 }
    if bun > 19 { score += 1 }
    if rr >= 30 { score += 1 }
    if sbp < 90 || dbp <= 60 { score += 1 }
    if age >= 65 { score += 1 }

    let risk: RiskLevel
    let interpretation: String
    switch score {
    case 0...1:
        risk = .low
        interpretation = "Low risk; outpatient treatment often appropriate."
    case 2:
        risk = .high
        interpretation = "Moderate risk; consider inpatient management."
    default:
        risk = .critical
        interpretation = "Severe risk; consider urgent hospitalization/ICU assessment."
    }

    return CalculationOutput(
        value: "Score \(score)/5",
        risk: risk,
        interpretation: interpretation,
        citation: "CURB-65"
    )
}

private let meldNa = AnyCalculator(
    id: "meld_na",
    name: "MELD-Na Score",
    category: .gastroenterology,
    description: "Liver disease severity and transplant priority",
    citation: "Kim et al., Hepatology 2008",
    fields: [
        .init(id: "bilirubin", label: "Bilirubin", unit: "mg/dL", type: .decimal, placeholder: "2.0"),
        .init(id: "inr", label: "INR", unit: nil, type: .decimal, placeholder: "1.8"),
        .init(id: "creatinine", label: "Creatinine", unit: "mg/dL", type: .decimal, placeholder: "1.4"),
        .init(id: "sodium", label: "Sodium", unit: "mEq/L", type: .decimal, placeholder: "132")
    ]
) { values, _ in
    let bilirubin = max(1.0, try requiredDecimal("bilirubin", values))
    let inr = max(1.0, try requiredDecimal("inr", values))
    let creatinine = min(4.0, max(1.0, try requiredDecimal("creatinine", values)))
    let sodium = min(137.0, max(125.0, try requiredDecimal("sodium", values)))

    let meld = FormulaConstants.meldLnBilirubinCoeff * log(bilirubin)
        + FormulaConstants.meldLnINRCoeff * log(inr)
        + FormulaConstants.meldLnCreatinineCoeff * log(creatinine)
        + FormulaConstants.meldIntercept
    let meldNaValue = meld
        + FormulaConstants.meldNaCoeffA * (137 - sodium)
        - (FormulaConstants.meldNaCoeffB * meld * (137 - sodium))
    let finalScore = Int(round(meldNaValue, places: 0))

    let risk: RiskLevel
    let interpretation: String
    switch finalScore {
    case ..<15:
        risk = .moderate
        interpretation = "Lower short-term mortality risk"
    case 15..<25:
        risk = .high
        interpretation = "Moderate mortality risk"
    default:
        risk = .critical
        interpretation = "High short-term mortality risk"
    }

    return CalculationOutput(
        value: "Score \(finalScore)",
        risk: risk,
        interpretation: interpretation,
        citation: "MELD-Na (Kim 2008)"
    )
}

private let childPugh = AnyCalculator(
    id: "child_pugh",
    name: "Child-Pugh Score",
    category: .gastroenterology,
    description: "Hepatic cirrhosis classification",
    citation: "Child and Turcotte",
    fields: [
        .init(id: "bilirubinPts", label: "Bilirubin points", unit: "1-3", type: .integer, placeholder: "2"),
        .init(id: "albuminPts", label: "Albumin points", unit: "1-3", type: .integer, placeholder: "2"),
        .init(id: "inrPts", label: "INR/PT points", unit: "1-3", type: .integer, placeholder: "2"),
        .init(id: "ascitesPts", label: "Ascites points", unit: "1-3", type: .integer, placeholder: "1"),
        .init(id: "encephalopathyPts", label: "Encephalopathy points", unit: "1-3", type: .integer, placeholder: "1")
    ]
) { values, _ in
    let keys = ["bilirubinPts", "albuminPts", "inrPts", "ascitesPts", "encephalopathyPts"]
    let total = try keys.reduce(0) { sum, key in
        let value = try requiredInt(key, values)
        guard (1...3).contains(value) else { throw CalculationError.invalid(key) }
        return sum + value
    }

    let risk: RiskLevel
    let interpretation: String
    if total <= 6 {
        risk = .moderate
        interpretation = "Child-Pugh class A"
    } else if total <= 9 {
        risk = .high
        interpretation = "Child-Pugh class B"
    } else {
        risk = .critical
        interpretation = "Child-Pugh class C"
    }

    return CalculationOutput(
        value: "Score \(total)",
        risk: risk,
        interpretation: interpretation,
        citation: "Child-Pugh"
    )
}

private let fib4 = AnyCalculator(
    id: "fib4",
    name: "FIB-4 Index",
    category: .gastroenterology,
    description: "Non-invasive liver fibrosis estimation",
    citation: "Sterling et al.",
    fields: [
        .init(id: "age", label: "Age", unit: "years", type: .decimal, placeholder: "58"),
        .init(id: "ast", label: "AST", unit: "U/L", type: .decimal, placeholder: "70"),
        .init(id: "alt", label: "ALT", unit: "U/L", type: .decimal, placeholder: "65"),
        .init(id: "platelets", label: "Platelets", unit: "10^9/L", type: .decimal, placeholder: "150")
    ]
) { values, _ in
    let age = try requiredDecimal("age", values)
    let ast = try requiredDecimal("ast", values)
    let alt = try requiredDecimal("alt", values)
    let platelets = try requiredDecimal("platelets", values)

    guard alt > 0, platelets > 0 else { throw CalculationError.invalid("alt/platelets") }
    let fib4Value = (age * ast) / (platelets * sqrt(alt))
    let value = round(fib4Value, places: 2)

    let risk: RiskLevel
    let interpretation: String
    if value < 1.3 {
        risk = .low
        interpretation = "Low probability of advanced fibrosis"
    } else if value <= 2.67 {
        risk = .high
        interpretation = "Intermediate probability; additional evaluation may be needed"
    } else {
        risk = .critical
        interpretation = "High probability of advanced fibrosis"
    }

    return CalculationOutput(
        value: "\(value)",
        risk: risk,
        interpretation: interpretation,
        citation: "FIB-4"
    )
}

private let bmi = AnyCalculator(
    id: "bmi",
    name: "BMI Calculator",
    category: .endocrine,
    description: "Body mass index with WHO classification",
    citation: "WHO BMI Classification",
    fields: [
        .init(id: "weight", label: "Weight", unit: nil, type: .decimal, placeholder: "70"),
        .init(id: "heightCm", label: "Height (metric)", unit: "cm", type: .decimal, placeholder: "175"),
        .init(id: "heightIn", label: "Height (imperial)", unit: "in", type: .decimal, placeholder: "69"),
        .init(id: "useMetric", label: "Use metric (1/0)", unit: nil, type: .integer, placeholder: "1")
    ]
) { values, _ in
    let useMetric = try? requiredFlag("useMetric", values)

    let weightRaw = try requiredDecimal("weight", values)
    let weightKg: Double
    let heightMeters: Double

    if useMetric == true || (useMetric == nil && values["heightCm"] != nil) {
        let heightCm = try requiredDecimal("heightCm", values)
        guard heightCm > 0 else { throw CalculationError.invalid("heightCm") }
        weightKg = weightRaw
        heightMeters = heightCm / 100.0
    } else {
        let heightIn = try requiredDecimal("heightIn", values)
        guard heightIn > 0 else { throw CalculationError.invalid("heightIn") }
        weightKg = weightRaw * FormulaConstants.poundsToKilograms
        heightMeters = heightIn * FormulaConstants.inchesToMeters
    }

    guard weightKg > 0, heightMeters > 0 else {
        throw CalculationError.invalid("weight/height")
    }

    let bmiValue = weightKg / pow(heightMeters, 2)
    let roundedBMI = round(bmiValue)

    let interpretation: String
    let risk: RiskLevel
    switch roundedBMI {
    case ..<18.5:
        interpretation = "Underweight"
        risk = .moderate
    case 18.5..<25:
        interpretation = "Normal weight"
        risk = .low
    case 25..<30:
        interpretation = "Overweight"
        risk = .moderate
    case 30..<35:
        interpretation = "Obesity class I"
        risk = .high
    default:
        interpretation = "Obesity class II/III"
        risk = .critical
    }

    return CalculationOutput(
        value: "\(roundedBMI) kg/m²",
        risk: risk,
        interpretation: interpretation,
        citation: "WHO Adult BMI"
    )
}

private let idealBodyWeight = AnyCalculator(
    id: "ideal_body_weight",
    name: "Ideal Body Weight",
    category: .endocrine,
    description: "Devine formula for dosing",
    citation: "Devine formula",
    fields: [
        .init(id: "heightIn", label: "Height", unit: "inches", type: .decimal, placeholder: "68"),
        .init(id: "female", label: "Female sex (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let heightIn = try requiredDecimal("heightIn", values)
    let female = try requiredFlag("female", values)
    guard heightIn > 0 else { throw CalculationError.invalid("heightIn") }

    let base = female ? 45.5 : 50.0
    let ibw = base + 2.3 * (heightIn - 60)
    let value = round(max(10, ibw))

    return CalculationOutput(
        value: "\(value) kg",
        risk: nil,
        interpretation: "Ideal body weight by Devine equation.",
        citation: "Devine"
    )
}

private let adjustedBodyWeight = AnyCalculator(
    id: "adjusted_body_weight",
    name: "Adjusted Body Weight",
    category: .endocrine,
    description: "Adjusted dosing weight for obesity",
    citation: "AdjBW = IBW + 0.4*(ABW-IBW)",
    fields: [
        .init(id: "actualWeight", label: "Actual body weight", unit: "kg", type: .decimal, placeholder: "120"),
        .init(id: "heightIn", label: "Height", unit: "inches", type: .decimal, placeholder: "68"),
        .init(id: "female", label: "Female sex (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let actual = try requiredDecimal("actualWeight", values)
    let heightIn = try requiredDecimal("heightIn", values)
    let female = try requiredFlag("female", values)

    let base = female ? 45.5 : 50.0
    let ibw = base + 2.3 * (heightIn - 60)
    let adj = ibw + 0.4 * (actual - ibw)
    let value = round(adj)

    return CalculationOutput(
        value: "\(value) kg",
        risk: nil,
        interpretation: "Adjusted body weight for dosing in obesity.",
        citation: "Common adjusted body weight equation"
    )
}

private let bmr = AnyCalculator(
    id: "bmr",
    name: "Basal Metabolic Rate",
    category: .endocrine,
    description: "Mifflin-St Jeor equation",
    citation: "Mifflin et al., AJCN 1990",
    fields: [
        .init(id: "weightKg", label: "Weight", unit: "kg", type: .decimal, placeholder: "82"),
        .init(id: "heightCm", label: "Height", unit: "cm", type: .decimal, placeholder: "175"),
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "45"),
        .init(id: "female", label: "Female sex (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let weightKg = try requiredDecimal("weightKg", values)
    let heightCm = try requiredDecimal("heightCm", values)
    let age = try requiredDecimal("age", values)
    let female = try requiredFlag("female", values)

    let sexTerm = female ? -161.0 : 5.0
    let result = 10 * weightKg + 6.25 * heightCm - 5 * age + sexTerm
    let value = Int(round(result, places: 0))

    return CalculationOutput(
        value: "\(value) kcal/day",
        risk: nil,
        interpretation: "Basal metabolic rate estimate by Mifflin-St Jeor.",
        citation: "Mifflin-St Jeor"
    )
}

private let estimatedDueDate = AnyCalculator(
    id: "estimated_due_date",
    name: "Estimated Due Date",
    category: .obgyn,
    description: "By LMP (Naegele rule)",
    citation: "Naegele's rule",
    fields: [
        .init(id: "lmp", label: "LMP date", unit: nil, type: .date, placeholder: "")
    ]
) { _, dates in
    guard let lmp = dates["lmp"] else {
        throw CalculationError.missing("lmp")
    }
    guard let edd = Calendar.current.date(byAdding: .day, value: 280, to: lmp) else {
        throw CalculationError.invalid("lmp")
    }

    let formatter = DateFormatter()
    formatter.dateStyle = .medium

    return CalculationOutput(
        value: formatter.string(from: edd),
        risk: nil,
        interpretation: "Estimated due date by Naegele rule (LMP + 280 days).",
        citation: "Naegele's rule"
    )
}

private let gestationalAge = AnyCalculator(
    id: "gestational_age",
    name: "Gestational Age",
    category: .obgyn,
    description: "Weeks + days from LMP",
    citation: "Standard obstetric dating",
    fields: [
        .init(id: "lmp", label: "LMP date", unit: nil, type: .date, placeholder: "")
    ]
) { _, dates in
    guard let lmp = dates["lmp"] else {
        throw CalculationError.missing("lmp")
    }
    let days = Calendar.current.dateComponents([.day], from: lmp, to: .now).day ?? 0
    guard days >= 0 else { throw CalculationError.invalid("lmp") }

    let weeks = days / 7
    let remainingDays = days % 7

    return CalculationOutput(
        value: "\(weeks)w \(remainingDays)d",
        risk: nil,
        interpretation: "Gestational age estimated from LMP.",
        citation: "Standard obstetric dating"
    )
}

private let bishopScore = AnyCalculator(
    id: "bishop",
    name: "Bishop Score",
    category: .obgyn,
    description: "Cervical readiness for induction",
    citation: "Bishop, 1964",
    fields: [
        .init(id: "dilationCm", label: "Dilation", unit: "cm", type: .decimal, placeholder: "2"),
        .init(id: "effacementPct", label: "Effacement", unit: "%", type: .integer, placeholder: "50"),
        .init(id: "station", label: "Station", unit: "-3 to +2", type: .integer, placeholder: "-2"),
        .init(id: "consistencyIndex", label: "Consistency", unit: "0=Firm,1=Medium,2=Soft", type: .integer, placeholder: "1"),
        .init(id: "positionIndex", label: "Position", unit: "0=Posterior,1=Mid,2=Anterior", type: .integer, placeholder: "0")
    ]
) { values, _ in
    let dilationCm = try requiredDecimal("dilationCm", values)
    let effacementPct = try requiredInt("effacementPct", values)
    let stationInput = try requiredInt("station", values)
    let consistencyInput = try requiredInt("consistencyIndex", values)
    let positionInput = try requiredInt("positionIndex", values)

    let dilation: Int
    switch dilationCm {
    case ..<1:
        dilation = 0
    case 1..<3:
        dilation = 1
    case 3..<5:
        dilation = 2
    default:
        dilation = 3
    }

    let effacement: Int
    switch effacementPct {
    case ...30:
        effacement = 0
    case 40...50:
        effacement = 1
    case 60...70:
        effacement = 2
    case 80...:
        effacement = 3
    default:
        // Handles gaps such as 31-39 and 51-59 by flooring to nearest lower tier.
        effacement = effacementPct < 40 ? 0 : 1
    }

    let station: Int
    switch stationInput {
    case -3:
        station = 0
    case -2:
        station = 1
    case -1, 0:
        station = 2
    case 1, 2:
        station = 3
    default:
        throw CalculationError.invalid("station")
    }

    let consistency: Int
    switch consistencyInput {
    case 0: consistency = 0 // Firm
    case 1: consistency = 1 // Medium
    case 2: consistency = 2 // Soft
    default: throw CalculationError.invalid("consistencyIndex")
    }

    let position: Int
    switch positionInput {
    case 0: position = 0 // Posterior
    case 1: position = 1 // Mid-position
    case 2: position = 2 // Anterior
    default: throw CalculationError.invalid("positionIndex")
    }

    let total = dilation + effacement + station + consistency + position
    let interpretation: String
    let risk: RiskLevel

    if total >= 8 {
        interpretation = "Favorable cervix for induction"
        risk = .low
    } else {
        interpretation = "Unfavorable cervix; consider ripening strategies"
        risk = .high
    }

    return CalculationOutput(
        value: "Score \(total)",
        risk: risk,
        interpretation: "\(interpretation) (D\(dilation) E\(effacement) S\(station) C\(consistency) P\(position)).",
        citation: "Bishop score"
    )
}

private let vbac = AnyCalculator(
    id: "vbac",
    name: "VBAC Success Calculator",
    category: .obgyn,
    description: "Simplified Grobman-style model",
    citation: "Grobman et al.",
    fields: [
        .init(id: "age", label: "Maternal age", unit: "years", type: .integer, placeholder: "30"),
        .init(id: "bmi", label: "Prepregnancy BMI", unit: "kg/m²", type: .decimal, placeholder: "29"),
        .init(id: "priorVaginalDelivery", label: "Prior vaginal delivery (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "recurringIndication", label: "Recurring indication for prior cesarean (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let age = Double(try requiredInt("age", values))
    let bmi = try requiredDecimal("bmi", values)
    let priorVaginal = try requiredFlag("priorVaginalDelivery", values)
    let recurringIndication = try requiredFlag("recurringIndication", values)

    var probability = 70.0
    probability -= max(0, age - 25) * 0.6
    probability -= max(0, bmi - 25) * 0.7
    if priorVaginal { probability += 15 }
    if recurringIndication { probability -= 20 }

    let finalProb = max(5.0, min(95.0, round(probability)))

    let risk: RiskLevel
    let interpretation: String
    if finalProb >= 70 {
        risk = .low
        interpretation = "Higher predicted chance of successful VBAC."
    } else if finalProb >= 40 {
        risk = .high
        interpretation = "Intermediate chance; shared decision-making recommended."
    } else {
        risk = .critical
        interpretation = "Lower predicted chance of successful VBAC."
    }

    return CalculationOutput(
        value: "\(finalProb)%",
        risk: risk,
        interpretation: interpretation,
        citation: "Simplified Grobman-style estimate"
    )
}

private let estimatedFetalWeight = AnyCalculator(
    id: "efw_hadlock",
    name: "Estimated Fetal Weight",
    category: .obgyn,
    description: "Hadlock formula from ultrasound biometrics",
    citation: "Hadlock et al., Radiology 1985",
    fields: [
        .init(id: "ac", label: "Abdominal circumference", unit: "cm", type: .decimal, placeholder: "31"),
        .init(id: "fl", label: "Femur length", unit: "cm", type: .decimal, placeholder: "7.0")
    ]
) { values, _ in
    let ac = try requiredDecimal("ac", values)
    let fl = try requiredDecimal("fl", values)
    guard ac > 0, fl > 0 else { throw CalculationError.invalid("ac/fl") }

    // Hadlock variant using AC and FL.
    let log10Efw = FormulaConstants.hadlockIntercept
        + (FormulaConstants.hadlockAcCoeff * ac)
        + (FormulaConstants.hadlockFlCoeff * fl)
        + (FormulaConstants.hadlockAcFlCoeff * ac * fl)
    let grams = pow(10, log10Efw)
    let value = Int(round(grams, places: 0))

    let risk: RiskLevel?
    let interpretation: String
    if value < 2500 {
        risk = .high
        interpretation = "Estimated weight may be below average gestational expectations."
    } else if value > 4000 {
        risk = .high
        interpretation = "Estimated macrosomia range."
    } else {
        risk = .low
        interpretation = "Estimated fetal weight in common term range."
    }

    return CalculationOutput(
        value: "\(value) g",
        risk: risk,
        interpretation: interpretation,
        citation: "Hadlock AC+FL variant"
    )
}

private let fetalGrowthPercentile = AnyCalculator(
    id: "fetal_growth_percentile",
    name: "Fetal Growth Percentile",
    category: .obgyn,
    description: "Estimated fetal growth percentile using gestational-age reference curve",
    citation: "Hadlock-based growth curve approximation",
    fields: [
        .init(id: "efwGrams", label: "Estimated fetal weight", unit: "g", type: .decimal, placeholder: "2200"),
        .init(id: "gaWeeks", label: "Gestational age", unit: "weeks", type: .decimal, placeholder: "34")
    ]
) { values, _ in
    let efw = try requiredDecimal("efwGrams", values)
    let gaWeeks = try requiredDecimal("gaWeeks", values)
    guard efw > 0, gaWeeks >= 20, gaWeeks <= 42 else {
        throw CalculationError.invalid("efwGrams/gaWeeks")
    }

    // Smooth MVP approximation to a term growth trajectory.
    let mean = 380 * pow(gaWeeks / 24.0, 2.6)
    let sd = max(80.0, mean * 0.18)
    let z = (efw - mean) / sd
    let percentile = max(1.0, min(99.0, round((50 + (z * 34.0)), places: 1)))

    let risk: RiskLevel
    let interpretation: String
    if percentile < 10 {
        risk = .high
        interpretation = "Small for gestational age range (<10th percentile)."
    } else if percentile > 90 {
        risk = .high
        interpretation = "Large for gestational age range (>90th percentile)."
    } else {
        risk = .low
        interpretation = "Estimated growth percentile in expected range."
    }

    return CalculationOutput(
        value: "\(percentile) percentile",
        risk: risk,
        interpretation: interpretation,
        citation: "Hadlock-style growth percentile approximation"
    )
}

private let postpartumHemorrhageRisk = AnyCalculator(
    id: "pph_risk",
    name: "Postpartum Hemorrhage Risk",
    category: .obgyn,
    description: "Rule-based intrapartum hemorrhage risk stratification",
    citation: "Common obstetric risk framework",
    fields: [
        .init(id: "priorPph", label: "Prior postpartum hemorrhage (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "multipleGestation", label: "Multiple gestation (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "prolongedLabor", label: "Prolonged/augmented labor (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "chorio", label: "Chorioamnionitis (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "plateletsLow", label: "Platelets <100k/coagulopathy (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "placentaIssue", label: "Placenta previa/accreta concern (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    var points = 0
    if try requiredFlag("priorPph", values) { points += 2 }
    if try requiredFlag("multipleGestation", values) { points += 1 }
    if try requiredFlag("prolongedLabor", values) { points += 1 }
    if try requiredFlag("chorio", values) { points += 1 }
    if try requiredFlag("plateletsLow", values) { points += 2 }
    if try requiredFlag("placentaIssue", values) { points += 3 }

    let risk: RiskLevel
    let interpretation: String
    if points <= 1 {
        risk = .low
        interpretation = "Low hemorrhage risk profile."
    } else if points <= 3 {
        risk = .high
        interpretation = "Moderate hemorrhage risk; prepare uterotonics and access plan."
    } else {
        risk = .critical
        interpretation = "High hemorrhage risk; active management and blood product planning recommended."
    }

    return CalculationOutput(
        value: "Risk points \(points)",
        risk: risk,
        interpretation: interpretation,
        citation: "Rule-based obstetric PPH risk"
    )
}

private let asccpManagement = AnyCalculator(
    id: "asccp_management",
    name: "ASCCP Management (Simplified)",
    category: .obgyn,
    description: "Simplified risk-based next-step guidance from cytology + HPV context",
    citation: "ASCCP 2019 risk-based framework (simplified clinical pathway)",
    fields: [
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "32"),
        .init(id: "pregnant", label: "Pregnant (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "cytology", label: "Cytology (0=NILM,1=ASC-US,2=LSIL,3=HSIL)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "hpvPositive", label: "High-risk HPV positive (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "hpv16or18", label: "HPV 16/18 (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "priorAbnormal", label: "Prior abnormal screen in last 5y (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let age = try requiredInt("age", values)
    let pregnant = try requiredFlag("pregnant", values)
    let cytology = try requiredInt("cytology", values)
    let hpvPositive = try requiredFlag("hpvPositive", values)
    let hpv16or18 = try requiredFlag("hpv16or18", values)
    let priorAbnormal = try requiredFlag("priorAbnormal", values)
    guard (0...3).contains(cytology) else { throw CalculationError.invalid("cytology") }

    let risk: RiskLevel
    let interpretation: String

    if cytology == 3 {
        risk = .critical
        interpretation = age >= 25
            ? "HSIL pattern: expedited treatment or immediate colposcopy is generally indicated."
            : "HSIL pattern in age <25: colposcopy with conservative management pathway."
    } else if hpv16or18 && cytology == 0 {
        risk = .high
        interpretation = "NILM with HPV16/18: colposcopy is generally recommended."
    } else if cytology == 2 && hpvPositive {
        risk = .high
        interpretation = "LSIL with hrHPV positivity: colposcopy is generally recommended."
    } else if cytology == 1 && hpvPositive && age >= 25 {
        risk = .high
        interpretation = "ASC-US with hrHPV positivity and age >=25: colposcopy is typically recommended."
    } else if cytology == 1 && !hpvPositive {
        risk = .low
        interpretation = "ASC-US with HPV negative: routine surveillance interval is typically acceptable."
    } else if cytology == 2 && !hpvPositive {
        risk = .moderate
        interpretation = "LSIL with HPV negative: 1-year surveillance is commonly used."
    } else if priorAbnormal {
        risk = .moderate
        interpretation = "History of recent abnormality increases risk; 1-year surveillance is commonly used."
    } else {
        risk = .low
        interpretation = "Low immediate risk pattern; routine screening interval is generally acceptable."
    }

    let pregnancyNote = pregnant ? " Pregnancy may modify biopsy/treatment timing." : ""

    return CalculationOutput(
        value: risk.title,
        risk: risk,
        interpretation: interpretation + pregnancyNote,
        citation: "ASCCP 2019 simplified action-threshold logic"
    )
}

private let romaScore = AnyCalculator(
    id: "roma_score",
    name: "ROMA Score",
    category: .obgyn,
    description: "Risk of ovarian malignancy algorithm using CA-125, HE4, menopausal status",
    citation: "Moore et al. ROMA algorithm",
    fields: [
        .init(id: "ca125", label: "CA-125", unit: "U/mL", type: .decimal, placeholder: "80"),
        .init(id: "he4", label: "HE4", unit: "pmol/L", type: .decimal, placeholder: "90"),
        .init(id: "postmenopausal", label: "Postmenopausal (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let ca125 = try requiredDecimal("ca125", values)
    let he4 = try requiredDecimal("he4", values)
    let postmenopausal = try requiredFlag("postmenopausal", values)
    guard ca125 > 0, he4 > 0 else { throw CalculationError.invalid("ca125/he4") }

    let pi: Double
    let cutoff: Double
    if postmenopausal {
        pi = -8.09 + (1.04 * log(he4)) + (0.732 * log(ca125))
        cutoff = 27.7
    } else {
        pi = -12.0 + (2.38 * log(he4)) + (0.0626 * log(ca125))
        cutoff = 13.1
    }

    let roma = round((exp(pi) / (1 + exp(pi))) * 100, places: 1)
    let highRisk = roma >= cutoff

    return CalculationOutput(
        value: "\(roma)%",
        risk: highRisk ? .high : .low,
        interpretation: highRisk ? "ROMA high-risk range for epithelial ovarian malignancy." : "ROMA low-risk range.",
        citation: "ROMA with menopausal-status-specific threshold"
    )
}

private let fraxSurrogate = AnyCalculator(
    id: "frax_surrogate",
    name: "FRAX Surrogate",
    category: .obgyn,
    description: "10-year osteoporotic fracture risk surrogate for menopause clinic triage",
    citation: "FRAX concept; surrogate screening model",
    fields: [
        .init(id: "age", label: "Age", unit: "years", type: .integer, placeholder: "67"),
        .init(id: "bmi", label: "BMI", unit: "kg/m²", type: .decimal, placeholder: "23"),
        .init(id: "priorFracture", label: "Prior fragility fracture (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "parentHipFracture", label: "Parent hip fracture (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "smoker", label: "Current smoker (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "steroids", label: "Glucocorticoids (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "rheumatoidArthritis", label: "Rheumatoid arthritis (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let age = Double(try requiredInt("age", values))
    let bmi = try requiredDecimal("bmi", values)
    guard age >= 40, age <= 90, bmi > 0 else { throw CalculationError.invalid("age/bmi") }

    var riskScore = 2.0
    riskScore += max(0, age - 50) * 0.25
    riskScore += bmi < 20 ? 2.0 : 0
    if try requiredFlag("priorFracture", values) { riskScore += 4.0 }
    if try requiredFlag("parentHipFracture", values) { riskScore += 3.0 }
    if try requiredFlag("smoker", values) { riskScore += 1.5 }
    if try requiredFlag("steroids", values) { riskScore += 2.0 }
    if try requiredFlag("rheumatoidArthritis", values) { riskScore += 1.5 }

    let tenYear = max(1.0, min(45.0, round(riskScore, places: 1)))

    let risk: RiskLevel
    let interpretation: String
    if tenYear < 10 {
        risk = .low
        interpretation = "Lower estimated major osteoporotic fracture risk."
    } else if tenYear < 20 {
        risk = .high
        interpretation = "Intermediate estimated fracture risk."
    } else {
        risk = .critical
        interpretation = "Higher estimated fracture risk; treatment discussion is often warranted."
    }

    return CalculationOutput(
        value: "\(tenYear)% (10-year)",
        risk: risk,
        interpretation: interpretation,
        citation: "FRAX-style surrogate estimate (MVP)"
    )
}

private let capriniVTE = AnyCalculator(
    id: "caprini_vte",
    name: "Caprini VTE Risk",
    category: .obgyn,
    description: "Perioperative venous thromboembolism risk stratification",
    citation: "Caprini risk assessment model",
    fields: [
        .init(id: "agePoints", label: "Age points", unit: "0-3", type: .integer, placeholder: "1"),
        .init(id: "bmiGt25", label: "BMI >25 (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "majorSurgery", label: "Major surgery >45 min (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "priorVTE", label: "Prior VTE (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "cancer", label: "Active cancer (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "thrombophilia", label: "Known thrombophilia (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "immobility", label: "Immobility >=72h (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "estrogen", label: "Estrogen therapy/OCP (1/0)", unit: nil, type: .integer, placeholder: "0")
    ]
) { values, _ in
    let agePoints = try requiredInt("agePoints", values)
    guard (0...3).contains(agePoints) else { throw CalculationError.invalid("agePoints") }

    var score = agePoints
    if try requiredFlag("bmiGt25", values) { score += 1 }
    if try requiredFlag("majorSurgery", values) { score += 2 }
    if try requiredFlag("priorVTE", values) { score += 3 }
    if try requiredFlag("cancer", values) { score += 2 }
    if try requiredFlag("thrombophilia", values) { score += 3 }
    if try requiredFlag("immobility", values) { score += 1 }
    if try requiredFlag("estrogen", values) { score += 1 }

    let risk: RiskLevel
    let interpretation: String
    if score <= 1 {
        risk = .low
        interpretation = "Low Caprini risk."
    } else if score <= 4 {
        risk = .moderate
        interpretation = "Moderate Caprini risk; consider mechanical prophylaxis."
    } else if score <= 8 {
        risk = .high
        interpretation = "High Caprini risk; pharmacologic prophylaxis is often considered."
    } else {
        risk = .critical
        interpretation = "Very high Caprini risk; enhanced prophylaxis strategy is often needed."
    }

    return CalculationOutput(
        value: "Score \(score)",
        risk: risk,
        interpretation: interpretation,
        citation: "Caprini RAM (simplified variable set)"
    )
}

private let pcosRotterdam = AnyCalculator(
    id: "pcos_rotterdam",
    name: "PCOS Rotterdam Criteria",
    category: .endocrine,
    description: "Checklist support for Rotterdam PCOS diagnostic criteria",
    citation: "Rotterdam ESHRE/ASRM consensus",
    fields: [
        .init(id: "oligoAnovulation", label: "Oligo/anovulation present (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "clinicalHyperandrogenism", label: "Clinical/biochemical hyperandrogenism (1/0)", unit: nil, type: .integer, placeholder: "1"),
        .init(id: "polycysticOvarianMorphology", label: "PCOM on ultrasound (1/0)", unit: nil, type: .integer, placeholder: "0"),
        .init(id: "secondaryCausesExcluded", label: "Secondary causes excluded (1/0)", unit: nil, type: .integer, placeholder: "1")
    ]
) { values, _ in
    let oligo = try requiredFlag("oligoAnovulation", values)
    let hyper = try requiredFlag("clinicalHyperandrogenism", values)
    let pcom = try requiredFlag("polycysticOvarianMorphology", values)
    let excluded = try requiredFlag("secondaryCausesExcluded", values)

    let criteriaCount = [oligo, hyper, pcom].filter { $0 }.count
    let meets = criteriaCount >= 2 && excluded

    let risk: RiskLevel = meets ? .high : .moderate
    let interpretation = meets
        ? "Meets Rotterdam threshold (>=2 criteria) with secondary causes excluded."
        : "Does not meet full Rotterdam threshold or secondary causes not excluded."

    return CalculationOutput(
        value: "\(criteriaCount)/3 criteria",
        risk: risk,
        interpretation: interpretation,
        citation: "Rotterdam criteria support tool"
    )
}

private let freeAndrogenIndex = AnyCalculator(
    id: "free_androgen_index",
    name: "Free Androgen Index",
    category: .endocrine,
    description: "FAI = total testosterone / SHBG * 100",
    citation: "Standard androgen assessment formula",
    fields: [
        .init(id: "totalTestosterone", label: "Total testosterone", unit: "nmol/L", type: .decimal, placeholder: "2.3"),
        .init(id: "shbg", label: "SHBG", unit: "nmol/L", type: .decimal, placeholder: "40")
    ]
) { values, _ in
    let tt = try requiredDecimal("totalTestosterone", values)
    let shbg = try requiredDecimal("shbg", values)
    guard tt >= 0, shbg > 0 else { throw CalculationError.invalid("totalTestosterone/shbg") }

    let fai = round((tt / shbg) * 100, places: 2)

    let risk: RiskLevel
    let interpretation: String
    if fai < 5 {
        risk = .low
        interpretation = "FAI in commonly low-normal range."
    } else if fai < 8 {
        risk = .moderate
        interpretation = "Borderline elevated FAI."
    } else {
        risk = .high
        interpretation = "Elevated FAI; supports biochemical hyperandrogenism context."
    }

    return CalculationOutput(
        value: "\(fai)",
        risk: risk,
        interpretation: interpretation,
        citation: "FAI = TT/SHBG * 100"
    )
}

private let homaIR = AnyCalculator(
    id: "homa_ir",
    name: "HOMA-IR",
    category: .endocrine,
    description: "Homeostatic model assessment for insulin resistance",
    citation: "Matthews et al. HOMA model",
    fields: [
        .init(id: "fastingInsulin", label: "Fasting insulin", unit: "uIU/mL", type: .decimal, placeholder: "18"),
        .init(id: "fastingGlucose", label: "Fasting glucose", unit: "mg/dL", type: .decimal, placeholder: "102")
    ]
) { values, _ in
    let insulin = try requiredDecimal("fastingInsulin", values)
    let glucose = try requiredDecimal("fastingGlucose", values)
    guard insulin >= 0, glucose > 0 else { throw CalculationError.invalid("fastingInsulin/fastingGlucose") }

    let homa = round((insulin * glucose) / 405.0, places: 2)

    let risk: RiskLevel
    let interpretation: String
    if homa < 2 {
        risk = .low
        interpretation = "Lower insulin resistance range."
    } else if homa < 2.9 {
        risk = .moderate
        interpretation = "Intermediate insulin resistance range."
    } else {
        risk = .high
        interpretation = "Higher insulin resistance range."
    }

    return CalculationOutput(
        value: "\(homa)",
        risk: risk,
        interpretation: interpretation,
        citation: "HOMA-IR = insulin*glucose/405"
    )
}

private let magnesiumSulfateDosing = AnyCalculator(
    id: "magnesium_sulfate_dosing",
    name: "Magnesium Sulfate Dosing",
    category: .obgyn,
    description: "Preeclampsia/eclampsia loading and maintenance dose planner",
    citation: "ACOG severe preeclampsia management conventions",
    fields: [
        .init(id: "loadingDoseG", label: "Loading dose", unit: "g", type: .decimal, placeholder: "4"),
        .init(id: "maintenanceGPerHour", label: "Maintenance rate", unit: "g/hour", type: .decimal, placeholder: "2"),
        .init(id: "durationHours", label: "Maintenance duration", unit: "hours", type: .decimal, placeholder: "24")
    ]
) { values, _ in
    let loading = try requiredDecimal("loadingDoseG", values)
    let maintenance = try requiredDecimal("maintenanceGPerHour", values)
    let hours = try requiredDecimal("durationHours", values)
    guard loading > 0, maintenance >= 0, hours >= 0 else {
        throw CalculationError.invalid("loadingDoseG/maintenanceGPerHour/durationHours")
    }

    let total = round(loading + (maintenance * hours), places: 1)
    let risk: RiskLevel
    let interpretation: String
    if (4.0...6.0).contains(loading) && (1.0...2.0).contains(maintenance) {
        risk = .low
        interpretation = "Dose range matches common seizure prophylaxis protocols."
    } else {
        risk = .high
        interpretation = "Entered regimen is outside common loading/maintenance ranges; verify protocol."
    }

    return CalculationOutput(
        value: "\(total) g total",
        risk: risk,
        interpretation: interpretation,
        citation: "MgSO4 total = loading + maintenance*hours"
    )
}

private let bhcgTrend = AnyCalculator(
    id: "bhcg_trend",
    name: "Beta-hCG Trend",
    category: .obgyn,
    description: "Serial beta-hCG trend and doubling-time estimate",
    citation: "Serial hCG kinetics in early pregnancy",
    fields: [
        .init(id: "initialBhcg", label: "Initial beta-hCG", unit: "mIU/mL", type: .decimal, placeholder: "1200"),
        .init(id: "followupBhcg", label: "Follow-up beta-hCG", unit: "mIU/mL", type: .decimal, placeholder: "2000"),
        .init(id: "hoursBetween", label: "Hours between tests", unit: "hours", type: .decimal, placeholder: "48")
    ]
) { values, _ in
    let initial = try requiredDecimal("initialBhcg", values)
    let followup = try requiredDecimal("followupBhcg", values)
    let hours = try requiredDecimal("hoursBetween", values)
    guard initial > 0, followup > 0, hours > 0 else {
        throw CalculationError.invalid("initialBhcg/followupBhcg/hoursBetween")
    }

    let ratio = followup / initial
    let pctChange = round(((ratio - 1) * 100), places: 1)
    let risk: RiskLevel
    let interpretation: String
    let value: String

    if ratio <= 0 {
        throw CalculationError.invalid("followupBhcg")
    } else if ratio == 1 {
        risk = .high
        interpretation = "Plateau pattern; requires clinical follow-up."
        value = "\(pctChange)% change"
    } else if ratio > 1 {
        let doubling = round((hours * log(2)) / log(ratio), places: 1)
        if ratio >= 1.53 && hours >= 48 {
            risk = .low
            interpretation = "Rise pattern is commonly compatible with viable early IUP trend."
        } else {
            risk = .high
            interpretation = "Suboptimal rise for interval; consider close follow-up."
        }
        value = "\(pctChange)% change, doubling ~\(doubling) h"
    } else {
        risk = .critical
        interpretation = "Declining trend; evaluate for failing or ectopic pregnancy context."
        value = "\(pctChange)% change"
    }

    return CalculationOutput(
        value: value,
        risk: risk,
        interpretation: interpretation,
        citation: "Serial beta-hCG trend assessment"
    )
}

private let sofa = AnyCalculator(
    id: "sofa",
    name: "SOFA Score",
    category: .general,
    description: "Sequential organ failure assessment",
    citation: "Vincent et al.",
    fields: [
        .init(id: "resp", label: "Respiratory subscore", unit: "0-4", type: .integer, placeholder: "1"),
        .init(id: "coag", label: "Coagulation subscore", unit: "0-4", type: .integer, placeholder: "1"),
        .init(id: "liver", label: "Liver subscore", unit: "0-4", type: .integer, placeholder: "1"),
        .init(id: "cv", label: "Cardiovascular subscore", unit: "0-4", type: .integer, placeholder: "1"),
        .init(id: "cns", label: "CNS subscore", unit: "0-4", type: .integer, placeholder: "1"),
        .init(id: "renal", label: "Renal subscore", unit: "0-4", type: .integer, placeholder: "1")
    ]
) { values, _ in
    let keys = ["resp", "coag", "liver", "cv", "cns", "renal"]
    let total = try keys.reduce(0) { sum, key in
        let value = try requiredInt(key, values)
        guard (0...4).contains(value) else { throw CalculationError.invalid(key) }
        return sum + value
    }

    let risk: RiskLevel
    let interpretation: String
    if total <= 6 {
        risk = .moderate
        interpretation = "Lower organ dysfunction burden."
    } else if total <= 10 {
        risk = .high
        interpretation = "Moderate organ dysfunction burden."
    } else {
        risk = .critical
        interpretation = "High organ dysfunction burden and mortality risk."
    }

    return CalculationOutput(
        value: "Score \(total)/24",
        risk: risk,
        interpretation: interpretation,
        citation: "SOFA"
    )
}

private let gcs = AnyCalculator(
    id: "gcs",
    name: "Glasgow Coma Scale",
    category: .general,
    description: "Neurologic status assessment",
    citation: "Teasdale and Jennett",
    fields: [
        .init(id: "eye", label: "Eye response", unit: "1-4", type: .integer, placeholder: "4"),
        .init(id: "verbal", label: "Verbal response", unit: "1-5", type: .integer, placeholder: "5"),
        .init(id: "motor", label: "Motor response", unit: "1-6", type: .integer, placeholder: "6")
    ]
) { values, _ in
    let eye = try requiredInt("eye", values)
    let verbal = try requiredInt("verbal", values)
    let motor = try requiredInt("motor", values)

    let total = eye + verbal + motor
    let risk: RiskLevel
    let interpretation: String

    if total >= 13 {
        risk = .low
        interpretation = "Mild injury range"
    } else if total >= 9 {
        risk = .high
        interpretation = "Moderate injury range"
    } else {
        risk = .critical
        interpretation = "Severe injury range"
    }

    return CalculationOutput(
        value: "Score \(total)/15",
        risk: risk,
        interpretation: interpretation,
        citation: "GCS"
    )
}

private let apgar = AnyCalculator(
    id: "apgar",
    name: "APGAR Score",
    category: .general,
    description: "Neonatal assessment at birth",
    citation: "Apgar, 1952",
    fields: [
        .init(id: "appearance", label: "Appearance", unit: "0-2", type: .integer, placeholder: "2"),
        .init(id: "pulse", label: "Pulse", unit: "0-2", type: .integer, placeholder: "2"),
        .init(id: "grimace", label: "Grimace", unit: "0-2", type: .integer, placeholder: "2"),
        .init(id: "activity", label: "Activity", unit: "0-2", type: .integer, placeholder: "2"),
        .init(id: "respiration", label: "Respiration", unit: "0-2", type: .integer, placeholder: "2")
    ]
) { values, _ in
    let appearance = try requiredInt("appearance", values)
    let pulse = try requiredInt("pulse", values)
    let grimace = try requiredInt("grimace", values)
    let activity = try requiredInt("activity", values)
    let respiration = try requiredInt("respiration", values)

    let total = appearance + pulse + grimace + activity + respiration

    let risk: RiskLevel
    let interpretation: String
    switch total {
    case 7...10:
        risk = .low
        interpretation = "Generally reassuring"
    case 4...6:
        risk = .high
        interpretation = "Moderately depressed; evaluate and support"
    default:
        risk = .critical
        interpretation = "Severely depressed; immediate resuscitative support"
    }

    return CalculationOutput(
        value: "Score \(total)/10",
        risk: risk,
        interpretation: interpretation,
        citation: "APGAR"
    )
}
