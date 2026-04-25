//
//  HistoryView.swift
//  Smart Subscribe
//

import SwiftUI

struct HistoryView: View {
    var store: SubscriptionStore

    var body: some View {
        NavigationStack {
            Group {
                if store.monthlyHistory.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(store.monthlyHistory) { record in
                                monthCard(record)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Past Months")
        }
    }

    // MARK: - Month Card

    private func monthCard(_ record: MonthlyRecord) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text(record.displayName)
                    .font(.title3)
                    .fontWeight(.bold)
                Spacer()
                Text("$\(record.totalCost, specifier: "%.2f")")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(.blue)
            }

            Divider()

            // Category breakdown
            HStack(spacing: 12) {
                ForEach(SubscriptionCategory.allCases) { category in
                    let categoryCost = record.subscriptions
                        .filter { $0.category == category && $0.isActive }
                        .reduce(0) { $0 + $1.monthlyCost }
                    let count = record.subscriptions
                        .filter { $0.category == category && $0.isActive }
                        .count

                    VStack(spacing: 4) {
                        Image(systemName: category.systemImage)
                            .font(.callout)
                            .foregroundStyle(color(for: category))
                        Text("$\(categoryCost, specifier: "%.2f")")
                            .font(.system(.caption, design: .rounded, weight: .semibold))
                        Text("\(count)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            Divider()

            // Subscription tiles grid
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10),
                GridItem(.flexible(), spacing: 10)
            ], spacing: 10) {
                ForEach(record.subscriptions.filter(\.isActive)) { subscription in
                    VStack(spacing: 4) {
                        Image(systemName: subscription.platformIcon)
                            .font(.title3)
                            .foregroundStyle(color(for: subscription.category))

                        Text(subscription.name)
                            .font(.system(size: 9))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        Text("$\(subscription.monthlyCost, specifier: "%.0f")")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                }
            }

            // Footer
            HStack {
                Text("\(record.activeCount) active subscriptions")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("Saved \(record.dateSaved, style: .date)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 50))
                .foregroundStyle(.secondary)
            Text("No History Yet")
                .font(.title3)
                .fontWeight(.semibold)
            Text("Save your monthly subscriptions from\n\"Set Month\" to start tracking history")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    private func color(for category: SubscriptionCategory) -> Color {
        switch category {
        case .streaming: return .blue
        case .music: return .pink
        case .education: return .orange
        }
    }
}
