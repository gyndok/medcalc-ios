import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            AppBackground()

            TabView {
                CalculatorListView()
                    .tabItem {
                        Label("Calculators", systemImage: "function")
                    }

                FavoritesView()
                    .tabItem {
                        Label("Favorites", systemImage: "star.fill")
                    }

                HistoryView()
                    .tabItem {
                        Label("History", systemImage: "clock.fill")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "slider.horizontal.3")
                    }
            }
            .tint(AppTheme.brandPrimary)
            .toolbarBackground(AppTheme.surfaceSoft.opacity(0.96), for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
        }
    }
}
