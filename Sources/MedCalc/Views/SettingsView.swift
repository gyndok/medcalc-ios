import SwiftUI

struct SettingsView: View {
    @AppStorage("showDisclaimer") private var showDisclaimer = true
    @State private var animateIn = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    SectionHero(
                        title: "System Configuration",
                        subtitle: "Control disclaimer behavior and app-level metadata.",
                        icon: "slider.horizontal.3",
                        tint: AppTheme.brandPrimary
                    )
                    .staggeredReveal(index: 0, animate: animateIn)

                    CardShell {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Clinical Disclaimer")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)

                            Toggle("Show disclaimer on launch", isOn: $showDisclaimer)
                                .toggleStyle(.switch)
                                .tint(AppTheme.brandPrimary)
                                .foregroundStyle(AppTheme.textPrimary)

                            Text("MedCalc is a clinical decision support tool and is not a substitute for physician judgment. Verify all outputs against source guidelines.")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                        }
                    }
                    .staggeredReveal(index: 1, animate: animateIn)

                    CardShell {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("About")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)

                            settingRow("Version", "1.0 MVP")
                            settingRow("Offline Mode", "Enabled")
                            settingRow("Data Collection", "None")
                        }
                    }
                    .staggeredReveal(index: 2, animate: animateIn)
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            .navigationTitle("Settings")
            .toolbarBackground(AppTheme.surfaceSoft.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                animateIn = true
            }
        }
    }

    private func settingRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundStyle(AppTheme.textPrimary)
        }
    }
}
