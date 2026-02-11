# MedCalc - Medical Calculator App

iOS SwiftUI medical calculator application with 30+ calculators.

## Project Structure

- `MedCalc/` - Main application source code
  - `MedCalcApp.swift` - Main app entry point with SwiftData configuration
  - `Models/` - Data models (Calculator, BMICalculator, etc.)
  - `Views/` - SwiftUI views (ContentView, etc.)
  - `ViewModels/` - View models (to be implemented)
  - `Repositories/` - Data access layer (CalculatorRepository)
- `Tests/` - Unit tests
- `Package.swift` - Swift Package Manager configuration

## Setup

This is an iOS SwiftUI app targeting iOS 17+. It uses SwiftData for persistence.

## Build Commands

- Build: `swift build` (for package) or open in Xcode
- Test: `swift test` (for package tests)

## Current Status

Project structure created with:
- Basic SwiftUI app setup
- Calculator model with SwiftData
- BMI Calculator implementation
- CalculatorRepository with 30 predefined calculators
- Basic unit tests for BMI calculator

## Next Steps

1. Create Xcode project for iOS development
2. Implement additional calculator models
3. Build UI for calculator selection and calculation
4. Add more comprehensive tests