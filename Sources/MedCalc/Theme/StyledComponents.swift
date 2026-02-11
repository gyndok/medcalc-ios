import SwiftUI

struct AppBackground: View {
    var body: some View {
        ZStack {
            AppTheme.backgroundGradient
            Circle()
                .fill(AppTheme.brandAccent.opacity(0.14))
                .frame(width: 340, height: 340)
                .offset(x: 170, y: -280)
                .blur(radius: 30)
            Circle()
                .fill(AppTheme.brandPrimary.opacity(0.12))
                .frame(width: 260, height: 260)
                .offset(x: -180, y: 260)
                .blur(radius: 25)
        }
        .ignoresSafeArea()
    }
}

struct SectionHero: View {
    let title: String
    let subtitle: String
    let icon: String
    var tint: Color = AppTheme.brandPrimary

    var body: some View {
        CardShell {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(tint.opacity(0.18))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tint)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary)
                }
                Spacer()
            }
            .padding(.vertical, 2)
        }
    }
}

struct CardShell<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(14)
            .background(AppTheme.surface.opacity(0.92))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 8)
    }
}

struct StaggeredReveal: ViewModifier {
    let index: Int
    let animate: Bool

    func body(content: Content) -> some View {
        content
            .opacity(animate ? 1 : 0)
            .offset(y: animate ? 0 : 12)
            .scaleEffect(animate ? 1 : 0.99)
            .animation(
                .easeOut(duration: 0.38).delay(Double(index) * 0.035),
                value: animate
            )
    }
}

extension View {
    func staggeredReveal(index: Int, animate: Bool) -> some View {
        modifier(StaggeredReveal(index: index, animate: animate))
    }
}

struct CategoryBadge: View {
    let category: CalculatorCategory

    var body: some View {
        let tint = AppTheme.categoryColor(category)
        return HStack(spacing: 6) {
            Image(systemName: AppTheme.categorySymbol(category))
                .font(.caption)
            Text(category.rawValue)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(tint.opacity(0.16))
        .clipShape(Capsule())
    }
}

struct RiskBadge: View {
    let risk: RiskLevel?

    var body: some View {
        let color = AppTheme.riskColor(risk)
        HStack(spacing: 6) {
            Image(systemName: AppTheme.riskSymbol(risk))
                .font(.caption)
            Text(risk?.title ?? "Info")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.18))
        .clipShape(Capsule())
    }
}

struct EmptyStateCard: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        CardShell {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(AppTheme.brandAccent)
                Text(title)
                    .font(.system(.headline, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                Text(subtitle)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
        }
    }
}
