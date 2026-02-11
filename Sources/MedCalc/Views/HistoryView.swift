import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @Query(sort: \CalculationRecord.timestamp, order: .reverse) private var records: [CalculationRecord]
    @State private var animateIn = false

    private var riskDistribution: [RiskSlice] {
        let grouped = Dictionary(grouping: records.compactMap(recordRisk), by: { $0 })
        return grouped.map { RiskSlice(risk: $0.key, count: $0.value.count) }
            .sorted { $0.risk.rawValue < $1.risk.rawValue }
    }

    private var dailyTrend: [DailyCount] {
        let calendar = Calendar.current
        let cutoff = calendar.date(byAdding: .day, value: -13, to: .now) ?? .now
        let filtered = records.filter { $0.timestamp >= cutoff }

        let buckets = Dictionary(grouping: filtered) { record in
            calendar.startOfDay(for: record.timestamp)
        }

        return buckets.map { DailyCount(day: $0.key, count: $0.value.count) }
            .sorted { $0.day < $1.day }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    SectionHero(
                        title: "Outcome Timeline",
                        subtitle: "Track clinical usage patterns and risk mix across saved runs.",
                        icon: "chart.xyaxis.line",
                        tint: AppTheme.brandAccent
                    )
                    .staggeredReveal(index: 0, animate: animateIn)

                    if records.isEmpty {
                        EmptyStateCard(
                            title: "No History",
                            subtitle: "Saved calculations with notes will appear here.",
                            icon: "clock.badge.exclamationmark"
                        )
                        .staggeredReveal(index: 1, animate: animateIn)
                    } else {
                        analyticsCards
                            .staggeredReveal(index: 1, animate: animateIn)

                        ForEach(Array(records.enumerated()), id: \.element.id) { index, record in
                            CardShell {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(record.calculatorName)
                                            .font(.system(.headline, design: .rounded))
                                            .foregroundStyle(AppTheme.textPrimary)
                                        Spacer()
                                        Text(record.timestamp, style: .time)
                                            .font(.system(.caption, design: .rounded))
                                            .foregroundStyle(AppTheme.textSecondary)
                                    }

                                    HStack {
                                        Text(record.resultSummary)
                                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                            .foregroundStyle(AppTheme.brandAccent)
                                        Spacer()
                                        if let risk = recordRisk(record) {
                                            RiskBadge(risk: risk)
                                        }
                                    }

                                    Text(record.inputsSummary)
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(AppTheme.textSecondary)

                                    if !record.note.isEmpty {
                                        Text("Note: \(record.note)")
                                            .font(.system(.caption, design: .rounded))
                                            .foregroundStyle(AppTheme.textPrimary)
                                    }
                                }
                            }
                            .staggeredReveal(index: index + 2, animate: animateIn)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 20)
            }
            .navigationTitle("History")
            .toolbarBackground(AppTheme.surfaceSoft.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                animateIn = true
            }
        }
    }

    private var analyticsCards: some View {
        VStack(spacing: 14) {
            CardShell {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Risk Distribution")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)

                    if riskDistribution.isEmpty {
                        Text("No risk-tagged records yet")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                    } else {
                        Chart(riskDistribution) { row in
                            SectorMark(
                                angle: .value("Count", row.count),
                                innerRadius: .ratio(0.55),
                                angularInset: 1.2
                            )
                            .foregroundStyle(AppTheme.riskColor(row.risk).gradient)
                        }
                        .frame(height: 180)

                        HStack(spacing: 8) {
                            ForEach(riskDistribution) { row in
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(AppTheme.riskColor(row.risk))
                                        .frame(width: 8, height: 8)
                                    Text("\(row.risk.title) \(row.count)")
                                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                                        .foregroundStyle(AppTheme.textSecondary)
                                }
                            }
                        }
                    }
                }
            }

            CardShell {
                VStack(alignment: .leading, spacing: 10) {
                    Text("14-Day Activity")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(AppTheme.textPrimary)

                    if dailyTrend.isEmpty {
                        Text("Not enough recent records")
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(AppTheme.textSecondary)
                    } else {
                        Chart(dailyTrend) { row in
                            BarMark(
                                x: .value("Day", row.day, unit: .day),
                                y: .value("Count", row.count)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AppTheme.brandPrimary, AppTheme.brandAccent],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .cornerRadius(4)
                        }
                        .frame(height: 170)
                    }
                }
            }
        }
    }

    private func recordRisk(_ record: CalculationRecord) -> RiskLevel? {
        if let risk = RiskLevel(rawValue: record.riskRaw), !record.riskRaw.isEmpty {
            return risk
        }

        let text = record.resultSummary.lowercased()
        if text.contains("critical") { return .critical }
        if text.contains("high") { return .high }
        if text.contains("moderate") { return .moderate }
        if text.contains("low") { return .low }
        return nil
    }
}

private struct RiskSlice: Identifiable {
    let risk: RiskLevel
    let count: Int
    var id: String { risk.rawValue }
}

private struct DailyCount: Identifiable {
    let day: Date
    let count: Int
    var id: Date { day }
}
