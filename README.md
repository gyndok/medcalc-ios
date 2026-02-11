# MedCalc MVP

iOS 17+ SwiftUI medical calculator app scaffold based on `/Users/gyndok/.codex/workspaces/default/MedCalc_PRD_v1.1.md`.

## What's implemented
- Tab shell: Calculators, Favorites, History, Settings
- Offline local persistence with SwiftData
- Favorites via local UserDefaults
- Calculation history capped at last 20 records
- 40 calculators implemented (30 PRD + 10 OBGYN expansion calculators)
- Clinical hardening pass complete:
  - strict formula constants for source-derived equations
  - full fixture compute coverage across all 30 calculators
  - citation-keyword verification for all 30 calculators
  - boundary vector tests for the 17 calculators added in phase 2

## Calculator inventory (implemented)
- Cardiovascular: CHA₂DS₂-VASc, HEART, Wells PE, Wells DVT, RCRI, ASCVD
- Renal/Electrolytes: eGFR (CKD-EPI 2021), Creatinine Clearance, FENa, Anion Gap, Corrected Sodium, Corrected Calcium
- Pulmonary: A-a Gradient, CURB-65
- Gastroenterology: MELD-Na, Child-Pugh, FIB-4
- Endocrine/Metabolic: BMI, Ideal Body Weight, Adjusted Body Weight, BMR
- OBGYN: Estimated Due Date, Gestational Age, Bishop, VBAC, Estimated Fetal Weight, Postpartum Hemorrhage Risk
- General/Utility: SOFA, Glasgow Coma Scale, APGAR
- OBGYN expansion: Fetal Growth Percentile, ASCCP Management (simplified), ROMA, FRAX Surrogate, Caprini VTE, Rotterdam PCOS, Free Androgen Index, HOMA-IR, Magnesium Sulfate Dosing, beta-hCG Trend

## Generate the Xcode project
```bash
cd /Users/gyndok/.codex/workspaces/default/MedCalc
xcodegen generate
```

Then open `MedCalc.xcodeproj` and run the `MedCalc` scheme.

## Run tests (CLI)
```bash
cd /Users/gyndok/.codex/workspaces/default/MedCalc
xcodegen generate
xcodebuild test \
  -project MedCalc.xcodeproj \
  -scheme MedCalc \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
