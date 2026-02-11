import SwiftUI

struct CalculatorListView: View {
    @State private var query = ""
    @State private var animateIn = false

    private var filtered: [AnyCalculator] {
        if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return CalculatorRepository.calculators
        }

        return CalculatorRepository.calculators.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.category.rawValue.localizedCaseInsensitiveContains(query)
        }
    }

    private var grouped: [CalculatorCategory: [AnyCalculator]] {
        Dictionary(grouping: filtered, by: { $0.category })
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 18) {
                    TopSearchHero(query: $query)
                        .staggeredReveal(index: 0, animate: animateIn)

                    SectionHero(
                        title: "Clinical Calculator Suite",
                        subtitle: "Fast bedside tools with interpretation and citation context.",
                        icon: "waveform.path.ecg.rectangle",
                        tint: AppTheme.brandAccent
                    )
                    .staggeredReveal(index: 1, animate: animateIn)

                    ForEach(CalculatorCategory.allCases) { category in
                        if let items = grouped[category], !items.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    CategoryBadge(category: category)
                                    Spacer()
                                    Text("\(items.count)")
                                        .font(.system(.caption, design: .rounded).weight(.semibold))
                                        .foregroundStyle(AppTheme.textSecondary)
                                }

                                ForEach(items, id: \.id) { calculator in
                                    NavigationLink {
                                        CalculatorDetailView(calculator: calculator)
                                    } label: {
                                        CalculatorRowCard(calculator: calculator)
                                    }
                                    .buttonStyle(.plain)
                                    .staggeredReveal(
                                        index: items.firstIndex(where: { $0.id == calculator.id }) ?? 0,
                                        animate: animateIn
                                    )
                                }
                            }
                            .staggeredReveal(
                                index: CalculatorCategory.allCases.firstIndex(of: category) ?? 0,
                                animate: animateIn
                            )
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 10)
                .padding(.bottom, 20)
            }
            .background(Color.clear)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                animateIn = true
            }
        }
    }
}

private struct TopSearchHero: View {
    @Binding var query: String

    var body: some View {
        CardShell {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(AppTheme.brandPrimary.opacity(0.18))
                            .frame(width: 42, height: 42)
                        Image(systemName: "cross.case.fill")
                            .foregroundStyle(AppTheme.brandPrimary)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MedCalc")
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .foregroundStyle(AppTheme.textPrimary)
                        Text("Precision tools for bedside decisions")
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                }

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(AppTheme.textSecondary)
                    TextField("Search calculators", text: $query)
                        .textFieldStyle(.plain)
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(AppTheme.surfaceSoft)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }
}

private struct CalculatorRowCard: View {
    let calculator: AnyCalculator

    var body: some View {
        CardShell {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(calculator.name)
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)
                        Text(calculator.description)
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer()

                    if !calculator.isImplemented {
                        Text("MVP")
                            .font(.system(.caption2, design: .rounded).weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(AppTheme.brandPrimary.opacity(0.8))
                            .clipShape(Capsule())
                    }
                }

                HStack {
                    Image(systemName: AppTheme.categorySymbol(calculator.category))
                        .font(.caption)
                        .foregroundStyle(AppTheme.categoryColor(calculator.category))
                    Text(calculator.citation)
                        .lineLimit(1)
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
        }
    }
}
