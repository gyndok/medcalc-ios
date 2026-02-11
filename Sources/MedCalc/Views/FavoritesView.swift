import SwiftUI

struct FavoritesView: View {
    @Environment(AppState.self) private var appState
    @State private var animateIn = false

    private var favoriteCalculators: [AnyCalculator] {
        CalculatorRepository.calculators.filter { appState.favoriteIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    SectionHero(
                        title: "Pinned Clinical Tools",
                        subtitle: "Your highest-frequency calculators for faster encounters.",
                        icon: "star.circle.fill",
                        tint: .yellow
                    )
                    .staggeredReveal(index: 0, animate: animateIn)

                    if favoriteCalculators.isEmpty {
                        EmptyStateCard(
                            title: "No Favorites Yet",
                            subtitle: "Star a calculator from the detail screen for fast access during rounds.",
                            icon: "star.circle.fill"
                        )
                        .staggeredReveal(index: 1, animate: animateIn)
                    } else {
                        ForEach(Array(favoriteCalculators.enumerated()), id: \.element.id) { index, calculator in
                            NavigationLink {
                                CalculatorDetailView(calculator: calculator)
                            } label: {
                                CardShell {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text(calculator.name)
                                                .font(.system(.headline, design: .rounded))
                                                .foregroundStyle(AppTheme.textPrimary)
                                            Spacer()
                                            Image(systemName: "star.fill")
                                                .foregroundStyle(.yellow)
                                        }

                                        Text(calculator.description)
                                            .font(.system(.subheadline, design: .rounded))
                                            .foregroundStyle(AppTheme.textSecondary)

                                        CategoryBadge(category: calculator.category)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .staggeredReveal(index: index + 1, animate: animateIn)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            .navigationTitle("Favorites")
            .toolbarBackground(AppTheme.surfaceSoft.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                animateIn = true
            }
        }
    }
}
