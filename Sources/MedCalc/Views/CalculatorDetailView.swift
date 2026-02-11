import SwiftUI
import SwiftData

struct CalculatorDetailView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CalculationRecord.timestamp, order: .reverse) private var history: [CalculationRecord]

    let calculator: AnyCalculator

    @State private var numericInputs: [String: String] = [:]
    @State private var dateInputs: [String: Date] = [:]
    @State private var note: String = ""
    @State private var output: CalculationOutput?
    @State private var errorText: String?
    @State private var bmiUsesMetric = true
    @State private var bmiMetricWeight = ""
    @State private var bmiMetricHeightCm = ""
    @State private var bmiImperialWeightLb = ""
    @State private var bmiImperialFeet = ""
    @State private var bmiImperialInches = ""
    @State private var bishopDilationCm = ""
    @State private var bishopEffacementPct = ""
    @State private var bishopStation = -2
    @State private var bishopConsistency = 1
    @State private var bishopPosition = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headerCard

                if calculator.id == "bmi" {
                    CardShell {
                        BMICustomInputCard(
                            usesMetric: $bmiUsesMetric,
                            metricWeight: $bmiMetricWeight,
                            metricHeightCm: $bmiMetricHeightCm,
                            imperialWeightLb: $bmiImperialWeightLb,
                            imperialFeet: $bmiImperialFeet,
                            imperialInches: $bmiImperialInches
                        )
                    }
                } else if calculator.id == "bishop" {
                    CardShell {
                        BishopClinicalInputCard(
                            dilationCm: $bishopDilationCm,
                            effacementPct: $bishopEffacementPct,
                            station: $bishopStation,
                            consistency: $bishopConsistency,
                            position: $bishopPosition
                        )
                    }
                } else {
                    ForEach(calculator.fields) { field in
                        switch field.type {
                        case .date:
                            CardShell {
                                DateInputCard(
                                    title: field.label,
                                    value: Binding(
                                        get: { dateInputs[field.id] ?? .now },
                                        set: { dateInputs[field.id] = $0 }
                                    )
                                )
                            }
                        case .decimal, .integer:
                            CardShell {
                                NumericInputCard(
                                    title: field.label,
                                    placeholder: field.placeholder,
                                    unit: field.unit,
                                    keyboard: field.type == .integer ? .numberPad : .decimalPad,
                                    value: Binding(
                                        get: { numericInputs[field.id] ?? "" },
                                        set: { numericInputs[field.id] = $0 }
                                    )
                                )
                            }
                        }
                    }
                }

                if calculator.isImplemented {
                    Button {
                        runCalculation()
                    } label: {
                        HStack {
                            Image(systemName: "bolt.fill")
                            Text("Calculate")
                                .font(.system(.headline, design: .rounded).weight(.semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            LinearGradient(
                                colors: [AppTheme.brandPrimary, AppTheme.brandAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }

                if let errorText {
                    CardShell {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(AppTheme.critical)
                            Text(errorText)
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)
                        }
                    }
                }

                if let output {
                    ResultCard(output: output)
                        .transition(.move(edge: .bottom).combined(with: .opacity))

                    CardShell {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Save Note")
                                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                .foregroundStyle(AppTheme.textPrimary)

                            TextField("Brief clinical context", text: $note)
                                .textFieldStyle(.plain)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(AppTheme.surfaceSoft)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .foregroundStyle(AppTheme.textPrimary)

                            Button("Save to History") {
                                saveToHistory(output: output)
                            }
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .buttonStyle(.bordered)
                            .tint(AppTheme.brandPrimary)
                        }
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .navigationTitle(calculator.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppTheme.surfaceSoft.opacity(0.92), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .animation(.easeInOut(duration: 0.25), value: output?.risk?.rawValue ?? "none")
    }

    private var headerCard: some View {
        CardShell {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    CategoryBadge(category: calculator.category)
                    Spacer()
                    Button {
                        appState.toggleFavorite(calculator.id)
                    } label: {
                        Image(systemName: appState.isFavorite(calculator.id) ? "star.fill" : "star")
                            .font(.headline)
                            .foregroundStyle(.yellow)
                    }
                }

                Text(calculator.description)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)

                HStack(spacing: 6) {
                    Image(systemName: "book.pages")
                        .font(.caption)
                    Text(calculator.citation)
                        .lineLimit(2)
                        .font(.system(.caption, design: .rounded))
                }
                .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }

    private func runCalculation() {
        do {
            syncSpecializedInputsIfNeeded()
            output = try calculator.calculate(values: numericInputs, dates: dateInputs)
            errorText = nil
        } catch {
            output = nil
            errorText = error.localizedDescription
        }
    }

    private func saveToHistory(output: CalculationOutput) {
        let inputs = inputSummary()

        let record = CalculationRecord(
            calculatorID: calculator.id,
            calculatorName: calculator.name,
            inputsSummary: inputs,
            resultSummary: output.value,
            riskRaw: output.risk?.rawValue ?? "",
            note: note.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        modelContext.insert(record)

        if history.count >= 20, let oldest = history.last {
            modelContext.delete(oldest)
        }

        note = ""
    }

    private func syncSpecializedInputsIfNeeded() {
        if calculator.id == "bmi" {
            numericInputs["useMetric"] = bmiUsesMetric ? "1" : "0"
            if bmiUsesMetric {
                numericInputs["weight"] = bmiMetricWeight
                numericInputs["heightCm"] = bmiMetricHeightCm
                numericInputs["heightIn"] = ""
            } else {
                numericInputs["weight"] = bmiImperialWeightLb
                let feet = Double(bmiImperialFeet) ?? 0
                let inches = Double(bmiImperialInches) ?? 0
                numericInputs["heightIn"] = String(feet * 12 + inches)
                numericInputs["heightCm"] = ""
            }
        } else if calculator.id == "bishop" {
            numericInputs["dilationCm"] = bishopDilationCm
            numericInputs["effacementPct"] = bishopEffacementPct
            numericInputs["station"] = String(bishopStation)
            numericInputs["consistencyIndex"] = String(bishopConsistency)
            numericInputs["positionIndex"] = String(bishopPosition)
        }
    }

    private func inputSummary() -> String {
        if calculator.id == "bmi" {
            if bmiUsesMetric {
                return "Metric: \(bmiMetricWeight) kg, \(bmiMetricHeightCm) cm"
            }
            return "Imperial: \(bmiImperialWeightLb) lb, \(bmiImperialFeet) ft \(bmiImperialInches) in"
        }

        if calculator.id == "bishop" {
            let consistencyText = ["Firm", "Medium", "Soft"][max(0, min(2, bishopConsistency))]
            let positionText = ["Posterior", "Mid-position", "Anterior"][max(0, min(2, bishopPosition))]
            return "Dilation: \(bishopDilationCm) cm, Effacement: \(bishopEffacementPct)%, Station: \(bishopStation), Consistency: \(consistencyText), Position: \(positionText)"
        }

        return calculator.fields.map { field in
            let numeric = numericInputs[field.id] ?? ""
            let date = dateInputs[field.id].map {
                let formatter = DateFormatter()
                formatter.dateStyle = .short
                return formatter.string(from: $0)
            } ?? ""
            let value = numeric.isEmpty ? date : numeric
            return "\(field.label): \(value)"
        }
        .joined(separator: ", ")
    }
}

private struct NumericInputCard: View {
    let title: String
    let placeholder: String
    let unit: String?
    let keyboard: UIKeyboardType
    @Binding var value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            HStack(spacing: 8) {
                TextField(placeholder, text: $value)
                    .keyboardType(keyboard)
                    .textFieldStyle(.plain)
                    .foregroundStyle(AppTheme.textPrimary)
                    .font(.system(.body, design: .rounded))

                if let unit {
                    Text(unit)
                        .font(.system(.caption, design: .rounded).weight(.semibold))
                        .foregroundStyle(AppTheme.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(AppTheme.surface)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(AppTheme.surfaceSoft)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

private struct DateInputCard: View {
    let title: String
    @Binding var value: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            DatePicker("", selection: $value, displayedComponents: .date)
                .labelsHidden()
                .datePickerStyle(.compact)
                .tint(AppTheme.brandPrimary)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(AppTheme.surfaceSoft)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

private struct BMICustomInputCard: View {
    @Binding var usesMetric: Bool
    @Binding var metricWeight: String
    @Binding var metricHeightCm: String
    @Binding var imperialWeightLb: String
    @Binding var imperialFeet: String
    @Binding var imperialInches: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Unit System")
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            Picker("Units", selection: $usesMetric) {
                Text("Metric").tag(true)
                Text("Imperial").tag(false)
            }
            .pickerStyle(.segmented)

            if usesMetric {
                NumericInputCard(
                    title: "Weight",
                    placeholder: "70",
                    unit: "kg",
                    keyboard: .decimalPad,
                    value: $metricWeight
                )
                NumericInputCard(
                    title: "Height",
                    placeholder: "175",
                    unit: "cm",
                    keyboard: .decimalPad,
                    value: $metricHeightCm
                )
            } else {
                NumericInputCard(
                    title: "Weight",
                    placeholder: "154",
                    unit: "lb",
                    keyboard: .decimalPad,
                    value: $imperialWeightLb
                )
                HStack(spacing: 10) {
                    NumericInputCard(
                        title: "Height",
                        placeholder: "5",
                        unit: "ft",
                        keyboard: .numberPad,
                        value: $imperialFeet
                    )
                    NumericInputCard(
                        title: "",
                        placeholder: "9",
                        unit: "in",
                        keyboard: .numberPad,
                        value: $imperialInches
                    )
                }
            }
        }
    }
}

private struct BishopClinicalInputCard: View {
    @Binding var dilationCm: String
    @Binding var effacementPct: String
    @Binding var station: Int
    @Binding var consistency: Int
    @Binding var position: Int

    private let stationValues = [-3, -2, -1, 0, 1, 2]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Clinical Inputs")
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)

            NumericInputCard(
                title: "Dilation",
                placeholder: "2",
                unit: "cm",
                keyboard: .decimalPad,
                value: $dilationCm
            )
            NumericInputCard(
                title: "Effacement",
                placeholder: "50",
                unit: "%",
                keyboard: .numberPad,
                value: $effacementPct
            )

            VStack(alignment: .leading, spacing: 6) {
                Text("Station")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Picker("Station", selection: $station) {
                    ForEach(stationValues, id: \.self) { value in
                        Text(value > 0 ? "+\(value)" : "\(value)").tag(value)
                    }
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Consistency")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Picker("Consistency", selection: $consistency) {
                    Text("Firm").tag(0)
                    Text("Medium").tag(1)
                    Text("Soft").tag(2)
                }
                .pickerStyle(.segmented)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Position")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(AppTheme.textPrimary)
                Picker("Position", selection: $position) {
                    Text("Posterior").tag(0)
                    Text("Mid").tag(1)
                    Text("Anterior").tag(2)
                }
                .pickerStyle(.segmented)
            }
        }
    }
}

private struct ResultCard: View {
    let output: CalculationOutput

    var body: some View {
        let color = AppTheme.riskColor(output.risk)

        return CardShell {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(output.value)
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Spacer()
                    RiskBadge(risk: output.risk)
                }

                Text(output.interpretation)
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)

                HStack(spacing: 8) {
                    Image(systemName: AppTheme.riskSymbol(output.risk))
                        .font(.caption)
                    Text(output.citation)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .padding(2)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.24), color.opacity(0.08)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
        }
    }
}
