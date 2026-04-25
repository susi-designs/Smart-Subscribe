//
//  SetMonthView.swift
//  Smart Subscribe
//

import SwiftUI

struct SetMonthView: View {
    var store: SubscriptionStore
    @State private var showingAddSheet = false
    @State private var showingImportAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    currentMonthHeader
                    importFromLastMonthButton
                    subscriptionsByCategory
                    saveSnapshotButton
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(currentMonthYear)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddSubscriptionView(store: store)
            }
            .alert("Import Last Month?", isPresented: $showingImportAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Import") {
                    store.importFromLastMonth()
                }
            } message: {
                if let record = store.lastMonthRecord {
                    Text("This will replace your current subscriptions with data from \(record.displayName) (\(record.activeCount) subscriptions, $\(record.totalCost, specifier: "%.2f")/mo).")
                }
            }
        }
    }

    // MARK: - Current Month Header

    private var currentMonthHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(currentMonthYear)
                    .font(.title2)
                    .fontWeight(.bold)
                Text("\(store.currentSubscriptions.filter(\.isActive).count) active subscriptions")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("$\(store.totalMonthlyCost, specifier: "%.2f")")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(.blue)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Import from Last Month

    private var importFromLastMonthButton: some View {
        Group {
            if let record = store.lastMonthRecord {
                Button {
                    showingImportAlert = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "arrow.down.doc.fill")
                            .font(.title3)
                            .foregroundStyle(.orange)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Import from \(record.displayName)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text("\(record.activeCount) subscriptions - $\(record.totalCost, specifier: "%.2f")/mo")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Subscriptions by Category

    private var subscriptionsByCategory: some View {
        ForEach(SubscriptionCategory.allCases) { category in
            let subs = store.subscriptions(for: category)
            VStack(alignment: .leading, spacing: 12) {
                Label(category.rawValue, systemImage: category.systemImage)
                    .font(.headline)
                    .foregroundStyle(color(for: category))
                    .padding(.horizontal, 4)

                if subs.isEmpty {
                    Text("No \(category.rawValue.lowercased()) subscriptions")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 12) {
                        ForEach(subs) { subscription in
                            subscriptionTile(subscription)
                        }
                    }
                }
            }
        }
    }

    private func subscriptionTile(_ subscription: Subscription) -> some View {
        VStack(spacing: 6) {
            Image(systemName: subscription.platformIcon)
                .font(.system(size: 26))
                .foregroundStyle(subscription.isActive ? color(for: subscription.category) : .gray)

            Text(subscription.name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text("$\(subscription.monthlyCost, specifier: "%.2f")")
                .font(.system(.caption2, design: .rounded, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                Button {
                    store.toggleActive(subscription)
                } label: {
                    Image(systemName: subscription.isActive ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(subscription.isActive ? .green : .gray)
                        .font(.callout)
                }
                .buttonStyle(.plain)

                Button {
                    store.delete(subscription)
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(.red.opacity(0.7))
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(0.85, contentMode: .fit)
        .padding(8)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    subscription.isActive ? color(for: subscription.category).opacity(0.3) : Color.clear,
                    lineWidth: 1.5
                )
        )
        .opacity(subscription.isActive ? 1.0 : 0.5)
    }

    // MARK: - Save Snapshot

    private var saveSnapshotButton: some View {
        Button {
            store.saveMonthSnapshot()
        } label: {
            Label("Save This Month's Data", systemImage: "square.and.arrow.down.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .disabled(store.currentSubscriptions.isEmpty)
    }

    // MARK: - Helpers

    private func color(for category: SubscriptionCategory) -> Color {
        switch category {
        case .streaming: return .blue
        case .music: return .pink
        case .education: return .orange
        }
    }

    private var currentMonthYear: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: Date())
    }
}
