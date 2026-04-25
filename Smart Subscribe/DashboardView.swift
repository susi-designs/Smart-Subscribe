//
//  DashboardView.swift
//  Smart Subscribe
//

import SwiftUI
import Charts

struct DashboardView: View {
    var store: SubscriptionStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    yearlySummaryCard
                    yearlyBarChart
                    categoryBreakdown
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
        }
    }

    // MARK: - Yearly Summary Card

    private var yearlySummaryCard: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                Text("Yearly Overview")
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Text(currentYear)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }

            Divider()
                .overlay(.white.opacity(0.3))

            HStack(alignment: .firstTextBaseline) {
                Text("$\(store.totalMonthlyCost, specifier: "%.2f")")
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("this month")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
            }

            HStack {
                Label("$\(store.yearlyTotal, specifier: "%.2f") total this year", systemImage: "calendar")
                Spacer()
                Label("\(store.monthlyHistory.count) months saved", systemImage: "clock.arrow.circlepath")
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.8))
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.blue, .indigo],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Yearly Bar Chart

    private var yearlyBarChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Monthly Spending")
                .font(.headline)
                .padding(.horizontal, 4)

            Chart(store.yearlyChartData) { entry in
                BarMark(
                    x: .value("Month", entry.month),
                    y: .value("Cost", entry.cost)
                )
                .foregroundStyle(entry.isCurrent ? Color.blue : Color.blue.opacity(0.5))
                .cornerRadius(4)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let cost = value.as(Double.self) {
                            Text("$\(cost, specifier: "%.0f")")
                                .font(.caption2)
                        }
                    }
                }
            }
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .frame(height: 200)
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Category Breakdown

    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("This Month by Category")
                .font(.headline)
                .padding(.horizontal, 4)

            HStack(spacing: 12) {
                ForEach(SubscriptionCategory.allCases) { category in
                    categoryCard(for: category)
                }
            }
        }
    }

    private func categoryCard(for category: SubscriptionCategory) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: category.systemImage)
                .font(.title2)
                .foregroundStyle(color(for: category))

            Text(category.rawValue)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("$\(store.cost(for: category), specifier: "%.2f")")
                .font(.system(.callout, design: .rounded, weight: .semibold))

            Text("\(store.activeCount(for: category)) active")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Helpers

    private func color(for category: SubscriptionCategory) -> Color {
        switch category {
        case .streaming: return .blue
        case .music: return .pink
        case .education: return .orange
        }
    }

    private var currentYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter.string(from: Date())
    }
}
