import XCTest
@testable import MedCalc

final class CalculatorEngineTests: XCTestCase {
    func testAllCalculatorsImplemented() {
        XCTAssertEqual(CalculatorRepository.calculators.count, 40)
        XCTAssertTrue(CalculatorRepository.calculators.allSatisfy { $0.isImplemented })
    }

    func testAllCalculatorsComputeWithFixture() throws {
        for calculator in CalculatorRepository.calculators {
            let fixture = try fixtureForCalculator(id: calculator.id)
            XCTAssertNoThrow(try calculator.calculate(values: fixture.values, dates: fixture.dates), "Failed calculator: \(calculator.id)")
        }
    }

    func testCitationCoverageForAllCalculators() {
        let citationKeywords: [String: String] = [
            "chads2vasc": "Lip",
            "heart": "Six",
            "wells_pe": "Wells",
            "wells_dvt": "Wells",
            "rcri": "Lee",
            "ascvd": "Pooled",
            "egfr_ckd_epi_2021": "Inker",
            "creatinine_clearance": "Cockcroft",
            "fena": "FENa",
            "anion_gap": "AG",
            "corrected_sodium": "Katz",
            "corrected_calcium": "albumin",
            "aa_gradient": "Alveolar",
            "curb65": "CURB",
            "meld_na": "Kim",
            "child_pugh": "Child",
            "fib4": "Sterling",
            "bmi": "WHO",
            "ideal_body_weight": "Devine",
            "adjusted_body_weight": "AdjBW",
            "bmr": "Mifflin",
            "estimated_due_date": "Naegele",
            "gestational_age": "obstetric",
            "bishop": "Bishop",
            "vbac": "Grobman",
            "efw_hadlock": "Hadlock",
            "fetal_growth_percentile": "Hadlock",
            "pph_risk": "obstetric",
            "asccp_management": "ASCCP",
            "roma_score": "ROMA",
            "frax_surrogate": "FRAX",
            "caprini_vte": "Caprini",
            "pcos_rotterdam": "Rotterdam",
            "free_androgen_index": "androgen",
            "homa_ir": "HOMA",
            "magnesium_sulfate_dosing": "ACOG",
            "bhcg_trend": "hCG",
            "sofa": "Vincent",
            "gcs": "Teasdale",
            "apgar": "Apgar"
        ]

        for calculator in CalculatorRepository.calculators {
            let keyword = citationKeywords[calculator.id]
            XCTAssertNotNil(keyword, "Missing citation assertion for \(calculator.id)")
            if let keyword {
                XCTAssertTrue(calculator.citation.localizedCaseInsensitiveContains(keyword), "Calculator citation mismatch for \(calculator.id)")
            }
        }
    }

    func testRepresentativeNumericOutputs() throws {
        let bmi = try XCTUnwrap(CalculatorRepository.byID("bmi"))
        let bmiResult = try bmi.calculate(values: ["weight": "70", "heightCm": "175", "useMetric": "1"], dates: [:])
        XCTAssertEqual(bmiResult.value, "22.9 kg/m²")

        let gcs = try XCTUnwrap(CalculatorRepository.byID("gcs"))
        let gcsResult = try gcs.calculate(values: ["eye": "4", "verbal": "5", "motor": "6"], dates: [:])
        XCTAssertEqual(gcsResult.value, "Score 15/15")

        let rcri = try XCTUnwrap(CalculatorRepository.byID("rcri"))
        let rcriResult = try rcri.calculate(values: [
            "highRiskSurgery": "1", "ischemicHeartDisease": "0", "chf": "0",
            "cerebrovascular": "0", "insulin": "1", "creatinineGt2": "0"
        ], dates: [:])
        XCTAssertEqual(rcriResult.value, "Score 2/6")
    }

    func testBMIImperialMatchesMetric() throws {
        let bmi = try XCTUnwrap(CalculatorRepository.byID("bmi"))
        let metric = try bmi.calculate(values: ["weight": "70", "heightCm": "175", "useMetric": "1"], dates: [:])
        let imperial = try bmi.calculate(values: ["weight": "154.324", "heightIn": "68.8976", "useMetric": "0"], dates: [:])
        XCTAssertEqual(metric.value, imperial.value)
    }

    func testBishopClinicalExampleMapping() throws {
        let bishop = try XCTUnwrap(CalculatorRepository.byID("bishop"))
        let output = try bishop.calculate(values: [
            "dilationCm": "2",
            "effacementPct": "50",
            "station": "-2",
            "consistencyIndex": "1",
            "positionIndex": "0"
        ], dates: [:])

        XCTAssertEqual(output.value, "Score 4")
        XCTAssertEqual(output.risk, .high)
    }

    func testBoundaryVectorsForNew17Calculators() throws {
        try assertRisk("chads2vasc", ["age": "64", "sexFemale": "0", "chf": "0", "htn": "0", "dm": "0", "stroke": "0", "vascular": "0"], expected: .low)
        try assertRisk("chads2vasc", ["age": "75", "sexFemale": "1", "chf": "1", "htn": "1", "dm": "1", "stroke": "1", "vascular": "1"], expected: .critical)

        try assertRisk("heart", ["history": "0", "ecg": "0", "age": "0", "risk": "1", "troponin": "1"], expected: .low)
        try assertRisk("heart", ["history": "2", "ecg": "2", "age": "2", "risk": "2", "troponin": "2"], expected: .critical)

        try assertRisk("wells_pe", ["dvtSigns": "0", "peLikely": "0", "hrGt100": "0", "immobilization": "0", "priorVTE": "0", "hemoptysis": "0", "malignancy": "0"], expected: .moderate)
        try assertRisk("wells_pe", ["dvtSigns": "1", "peLikely": "1", "hrGt100": "1", "immobilization": "1", "priorVTE": "1", "hemoptysis": "1", "malignancy": "1"], expected: .critical)

        try assertRisk("wells_dvt", ["activeCancer": "0", "paralysis": "0", "bedridden": "0", "tenderness": "0", "entireLeg": "0", "calfSwelling": "0", "pittingEdema": "0", "collateralVeins": "0", "priorDVT": "0", "alternativeLikely": "1"], expected: .low)
        try assertRisk("wells_dvt", ["activeCancer": "1", "paralysis": "1", "bedridden": "1", "tenderness": "1", "entireLeg": "1", "calfSwelling": "1", "pittingEdema": "1", "collateralVeins": "1", "priorDVT": "1", "alternativeLikely": "0"], expected: .critical)

        try assertRisk("rcri", ["highRiskSurgery": "0", "ischemicHeartDisease": "0", "chf": "0", "cerebrovascular": "0", "insulin": "0", "creatinineGt2": "0"], expected: .low)
        try assertRisk("rcri", ["highRiskSurgery": "1", "ischemicHeartDisease": "1", "chf": "1", "cerebrovascular": "1", "insulin": "1", "creatinineGt2": "1"], expected: .critical)

        try assertRisk("ascvd", ["age": "40", "female": "1", "smoker": "0", "diabetes": "0", "sbp": "110", "bpTx": "0", "totalChol": "150", "hdl": "70"], expected: .low)
        try assertRisk("ascvd", ["age": "79", "female": "0", "smoker": "1", "diabetes": "1", "sbp": "190", "bpTx": "1", "totalChol": "300", "hdl": "25"], expected: .critical)

        try assertRisk("creatinine_clearance", ["age": "30", "weight": "80", "scr": "0.9", "female": "0"], expected: .low)
        try assertRisk("creatinine_clearance", ["age": "88", "weight": "45", "scr": "3.0", "female": "1"], expected: .critical)

        try assertRisk("aa_gradient", ["fio2": "21", "paco2": "40", "pao2": "95"], expected: .low)
        try assertRisk("aa_gradient", ["fio2": "100", "paco2": "60", "pao2": "50"], expected: .critical)

        try assertRisk("child_pugh", ["bilirubinPts": "1", "albuminPts": "1", "inrPts": "1", "ascitesPts": "1", "encephalopathyPts": "1"], expected: .moderate)
        try assertRisk("child_pugh", ["bilirubinPts": "3", "albuminPts": "3", "inrPts": "3", "ascitesPts": "3", "encephalopathyPts": "3"], expected: .critical)

        try assertRisk("fib4", ["age": "40", "ast": "30", "alt": "40", "platelets": "250"], expected: .low)
        try assertRisk("fib4", ["age": "75", "ast": "220", "alt": "60", "platelets": "80"], expected: .critical)

        try assertRisk("vbac", ["age": "24", "bmi": "22", "priorVaginalDelivery": "1", "recurringIndication": "0"], expected: .low)
        try assertRisk("vbac", ["age": "42", "bmi": "42", "priorVaginalDelivery": "0", "recurringIndication": "1"], expected: .critical)

        try assertRisk("efw_hadlock", ["ac": "20", "fl": "4.0"], expected: .high)
        try assertRisk("efw_hadlock", ["ac": "31", "fl": "7.0"], expected: .low)
        try assertRisk("fetal_growth_percentile", ["efwGrams": "1400", "gaWeeks": "34"], expected: .high)
        try assertRisk("fetal_growth_percentile", ["efwGrams": "2300", "gaWeeks": "34"], expected: .low)

        try assertRisk("pph_risk", ["priorPph": "0", "multipleGestation": "0", "prolongedLabor": "0", "chorio": "0", "plateletsLow": "0", "placentaIssue": "0"], expected: .low)
        try assertRisk("pph_risk", ["priorPph": "1", "multipleGestation": "1", "prolongedLabor": "1", "chorio": "1", "plateletsLow": "1", "placentaIssue": "1"], expected: .critical)
        try assertRisk("asccp_management", ["age": "31", "pregnant": "0", "cytology": "1", "hpvPositive": "0", "hpv16or18": "0", "priorAbnormal": "0"], expected: .low)
        try assertRisk("asccp_management", ["age": "33", "pregnant": "0", "cytology": "3", "hpvPositive": "1", "hpv16or18": "1", "priorAbnormal": "1"], expected: .critical)
        try assertRisk("roma_score", ["ca125": "20", "he4": "45", "postmenopausal": "0"], expected: .low)
        try assertRisk("roma_score", ["ca125": "250", "he4": "250", "postmenopausal": "1"], expected: .high)
        try assertRisk("frax_surrogate", ["age": "50", "bmi": "29", "priorFracture": "0", "parentHipFracture": "0", "smoker": "0", "steroids": "0", "rheumatoidArthritis": "0"], expected: .low)
        try assertRisk("frax_surrogate", ["age": "80", "bmi": "18", "priorFracture": "1", "parentHipFracture": "1", "smoker": "1", "steroids": "1", "rheumatoidArthritis": "1"], expected: .critical)
        try assertRisk("caprini_vte", ["agePoints": "0", "bmiGt25": "0", "majorSurgery": "0", "priorVTE": "0", "cancer": "0", "thrombophilia": "0", "immobility": "0", "estrogen": "0"], expected: .low)
        try assertRisk("caprini_vte", ["agePoints": "3", "bmiGt25": "1", "majorSurgery": "1", "priorVTE": "1", "cancer": "1", "thrombophilia": "1", "immobility": "1", "estrogen": "1"], expected: .critical)
        try assertRisk("pcos_rotterdam", ["oligoAnovulation": "1", "clinicalHyperandrogenism": "0", "polycysticOvarianMorphology": "0", "secondaryCausesExcluded": "1"], expected: .moderate)
        try assertRisk("pcos_rotterdam", ["oligoAnovulation": "1", "clinicalHyperandrogenism": "1", "polycysticOvarianMorphology": "0", "secondaryCausesExcluded": "1"], expected: .high)
        try assertRisk("free_androgen_index", ["totalTestosterone": "2.0", "shbg": "60"], expected: .low)
        try assertRisk("free_androgen_index", ["totalTestosterone": "4.0", "shbg": "20"], expected: .high)
        try assertRisk("homa_ir", ["fastingInsulin": "8", "fastingGlucose": "85"], expected: .low)
        try assertRisk("homa_ir", ["fastingInsulin": "25", "fastingGlucose": "120"], expected: .high)
        try assertRisk("magnesium_sulfate_dosing", ["loadingDoseG": "4", "maintenanceGPerHour": "2", "durationHours": "24"], expected: .low)
        try assertRisk("magnesium_sulfate_dosing", ["loadingDoseG": "8", "maintenanceGPerHour": "3", "durationHours": "24"], expected: .high)
        try assertRisk("bhcg_trend", ["initialBhcg": "1200", "followupBhcg": "2200", "hoursBetween": "48"], expected: .low)
        try assertRisk("bhcg_trend", ["initialBhcg": "1200", "followupBhcg": "1000", "hoursBetween": "48"], expected: .critical)

        try assertRisk("sofa", ["resp": "0", "coag": "0", "liver": "0", "cv": "0", "cns": "0", "renal": "0"], expected: .moderate)
        try assertRisk("sofa", ["resp": "4", "coag": "4", "liver": "4", "cv": "4", "cns": "4", "renal": "4"], expected: .critical)
    }

    func testNilRiskCalculatorsInNew17() throws {
        let ibw = try XCTUnwrap(CalculatorRepository.byID("ideal_body_weight"))
        XCTAssertNil(try ibw.calculate(values: ["heightIn": "68", "female": "0"], dates: [:]).risk)

        let adj = try XCTUnwrap(CalculatorRepository.byID("adjusted_body_weight"))
        XCTAssertNil(try adj.calculate(values: ["actualWeight": "120", "heightIn": "68", "female": "0"], dates: [:]).risk)

        let bmr = try XCTUnwrap(CalculatorRepository.byID("bmr"))
        XCTAssertNil(try bmr.calculate(values: ["weightKg": "82", "heightCm": "175", "age": "45", "female": "0"], dates: [:]).risk)
    }

    private func assertRisk(_ id: String, _ values: [String: String], expected: RiskLevel) throws {
        let calc = try XCTUnwrap(CalculatorRepository.byID(id))
        let output = try calc.calculate(values: values, dates: [:])
        XCTAssertEqual(output.risk, expected, "Unexpected risk for \(id)")
    }

    private func fixtureForCalculator(id: String) throws -> (values: [String: String], dates: [String: Date]) {
        let lmp = Calendar.current.date(from: DateComponents(year: 2025, month: 8, day: 1)) ?? Date()

        switch id {
        case "chads2vasc":
            return (["age": "72", "sexFemale": "1", "chf": "0", "htn": "1", "dm": "0", "stroke": "0", "vascular": "1"], [:])
        case "heart":
            return (["history": "1", "ecg": "1", "age": "1", "risk": "1", "troponin": "1"], [:])
        case "wells_pe":
            return (["dvtSigns": "0", "peLikely": "0", "hrGt100": "1", "immobilization": "0", "priorVTE": "0", "hemoptysis": "0", "malignancy": "0"], [:])
        case "wells_dvt":
            return (["activeCancer": "0", "paralysis": "0", "bedridden": "0", "tenderness": "1", "entireLeg": "0", "calfSwelling": "1", "pittingEdema": "1", "collateralVeins": "0", "priorDVT": "0", "alternativeLikely": "0"], [:])
        case "rcri":
            return (["highRiskSurgery": "0", "ischemicHeartDisease": "0", "chf": "0", "cerebrovascular": "0", "insulin": "0", "creatinineGt2": "0"], [:])
        case "ascvd":
            return (["age": "55", "female": "0", "smoker": "0", "diabetes": "0", "sbp": "130", "bpTx": "1", "totalChol": "200", "hdl": "48"], [:])
        case "egfr_ckd_epi_2021":
            return (["scr": "1.2", "age": "52", "isFemale": "1"], [:])
        case "creatinine_clearance":
            return (["age": "65", "weight": "75", "scr": "1.3", "female": "0"], [:])
        case "fena":
            return (["urineNa": "20", "plasmaNa": "140", "urineCr": "100", "plasmaCr": "2.0"], [:])
        case "anion_gap":
            return (["sodium": "140", "chloride": "104", "bicarb": "24"], [:])
        case "corrected_sodium":
            return (["na": "128", "glucose": "400"], [:])
        case "corrected_calcium":
            return (["ca": "8.2", "albumin": "2.8"], [:])
        case "aa_gradient":
            return (["fio2": "21", "paco2": "40", "pao2": "90"], [:])
        case "curb65":
            return (["confusion": "0", "bun": "18", "rr": "22", "sbp": "118", "dbp": "72", "age": "68"], [:])
        case "meld_na":
            return (["bilirubin": "2.0", "inr": "1.8", "creatinine": "1.4", "sodium": "132"], [:])
        case "child_pugh":
            return (["bilirubinPts": "2", "albuminPts": "2", "inrPts": "2", "ascitesPts": "1", "encephalopathyPts": "1"], [:])
        case "fib4":
            return (["age": "58", "ast": "70", "alt": "65", "platelets": "150"], [:])
        case "bmi":
            return (["weight": "70", "heightCm": "175", "useMetric": "1"], [:])
        case "ideal_body_weight":
            return (["heightIn": "68", "female": "0"], [:])
        case "adjusted_body_weight":
            return (["actualWeight": "120", "heightIn": "68", "female": "0"], [:])
        case "bmr":
            return (["weightKg": "82", "heightCm": "175", "age": "45", "female": "0"], [:])
        case "estimated_due_date":
            return ([:], ["lmp": lmp])
        case "gestational_age":
            return ([:], ["lmp": lmp])
        case "bishop":
            return (["dilationCm": "2", "effacementPct": "50", "station": "-2", "consistencyIndex": "1", "positionIndex": "0"], [:])
        case "vbac":
            return (["age": "30", "bmi": "29", "priorVaginalDelivery": "1", "recurringIndication": "0"], [:])
        case "efw_hadlock":
            return (["ac": "31", "fl": "7.0"], [:])
        case "fetal_growth_percentile":
            return (["efwGrams": "2200", "gaWeeks": "34"], [:])
        case "pph_risk":
            return (["priorPph": "0", "multipleGestation": "0", "prolongedLabor": "1", "chorio": "0", "plateletsLow": "0", "placentaIssue": "0"], [:])
        case "asccp_management":
            return (["age": "32", "pregnant": "0", "cytology": "1", "hpvPositive": "1", "hpv16or18": "0", "priorAbnormal": "0"], [:])
        case "roma_score":
            return (["ca125": "80", "he4": "90", "postmenopausal": "0"], [:])
        case "frax_surrogate":
            return (["age": "67", "bmi": "23", "priorFracture": "0", "parentHipFracture": "0", "smoker": "0", "steroids": "0", "rheumatoidArthritis": "0"], [:])
        case "caprini_vte":
            return (["agePoints": "1", "bmiGt25": "1", "majorSurgery": "1", "priorVTE": "0", "cancer": "0", "thrombophilia": "0", "immobility": "0", "estrogen": "0"], [:])
        case "pcos_rotterdam":
            return (["oligoAnovulation": "1", "clinicalHyperandrogenism": "1", "polycysticOvarianMorphology": "0", "secondaryCausesExcluded": "1"], [:])
        case "free_androgen_index":
            return (["totalTestosterone": "2.3", "shbg": "40"], [:])
        case "homa_ir":
            return (["fastingInsulin": "18", "fastingGlucose": "102"], [:])
        case "magnesium_sulfate_dosing":
            return (["loadingDoseG": "4", "maintenanceGPerHour": "2", "durationHours": "24"], [:])
        case "bhcg_trend":
            return (["initialBhcg": "1200", "followupBhcg": "2000", "hoursBetween": "48"], [:])
        case "sofa":
            return (["resp": "1", "coag": "1", "liver": "1", "cv": "1", "cns": "1", "renal": "1"], [:])
        case "gcs":
            return (["eye": "4", "verbal": "5", "motor": "6"], [:])
        case "apgar":
            return (["appearance": "2", "pulse": "2", "grimace": "2", "activity": "2", "respiration": "2"], [:])
        default:
            throw XCTSkip("Missing fixture for \(id)")
        }
    }
}
