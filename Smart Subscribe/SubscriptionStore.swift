//
//  SubscriptionStore.swift
//  Smart Subscribe
//

import Foundation
import Observation

@Observable
class SubscriptionStore {
    var currentSubscriptions: [Subscription] = [] {
        didSet { saveCurrentMonth() }
    }
    var monthlyHistory: [MonthlyRecord] = []

    // MARK: - Current Month Computed Properties

    var totalMonthlyCost: Double {
        currentSubscriptions.filter(\.isActive).reduce(0) { $0 + $1.monthlyCost }
    }

    func cost(for category: SubscriptionCategory) -> Double {
        currentSubscriptions.filter { $0.category == category && $0.isActive }.reduce(0) { $0 + $1.monthlyCost }
    }

    func subscriptions(for category: SubscriptionCategory) -> [Subscription] {
        currentSubscriptions.filter { $0.category == category }
    }

    func activeCount(for category: SubscriptionCategory) -> Int {
        currentSubscriptions.filter { $0.category == category && $0.isActive }.count
    }

    // MARK: - Yearly Chart Data

    /// Returns monthly cost data for every month in the current year, using history where available
    var yearlyChartData: [MonthChartEntry] {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let currentMonthKey = Self.monthKey(for: Date())
        let shortMonthSymbols = calendar.shortMonthSymbols

        return (1...12).map { month in
            let key = String(format: "%04d-%02d", currentYear, month)
            let label = shortMonthSymbols[month - 1]

            if key == currentMonthKey {
                return MonthChartEntry(month: label, cost: totalMonthlyCost, isCurrent: true)
            } else if let record = monthlyHistory.first(where: { $0.monthKey == key }) {
                return MonthChartEntry(month: label, cost: record.totalCost, isCurrent: false)
            } else {
                return MonthChartEntry(month: label, cost: 0, isCurrent: false)
            }
        }
    }

    var yearlyTotal: Double {
        yearlyChartData.reduce(0) { $0 + $1.cost }
    }

    // MARK: - Import from Last Month

    /// The most recent history record before the current month, if any
    var lastMonthRecord: MonthlyRecord? {
        let currentKey = Self.monthKey(for: Date())
        return monthlyHistory.first { $0.monthKey < currentKey }
    }

    /// Replaces current subscriptions with last month's data (new IDs so they're independent copies)
    func importFromLastMonth() {
        guard let record = lastMonthRecord else { return }
        currentSubscriptions = record.subscriptions.map { sub in
            Subscription(
                name: sub.name,
                category: sub.category,
                monthlyCost: sub.monthlyCost,
                isActive: sub.isActive
            )
        }
    }

    // MARK: - Mutations

    func add(_ subscription: Subscription) {
        currentSubscriptions.append(subscription)
    }

    /// Adds a subscription to the specified month. If it's the current month, adds to current list.
    /// Otherwise, adds directly to (or creates) the history record for that month.
    func add(_ subscription: Subscription, forMonthKey monthKey: String) {
        let currentKey = Self.monthKey(for: Date())
        if monthKey == currentKey {
            currentSubscriptions.append(subscription)
        } else {
            if let index = monthlyHistory.firstIndex(where: { $0.monthKey == monthKey }) {
                monthlyHistory[index].subscriptions.append(subscription)
            } else {
                let record = MonthlyRecord(
                    monthKey: monthKey,
                    subscriptions: [subscription],
                    dateSaved: Date()
                )
                monthlyHistory.append(record)
                monthlyHistory.sort { $0.monthKey > $1.monthKey }
            }
            saveHistory()
        }
    }

    func delete(_ subscription: Subscription) {
        currentSubscriptions.removeAll { $0.id == subscription.id }
    }

    func toggleActive(_ subscription: Subscription) {
        if let index = currentSubscriptions.firstIndex(where: { $0.id == subscription.id }) {
            currentSubscriptions[index].isActive.toggle()
        }
    }

    // MARK: - Month Snapshot

    func saveMonthSnapshot() {
        let key = Self.monthKey(for: Date())
        let record = MonthlyRecord(
            monthKey: key,
            subscriptions: currentSubscriptions,
            dateSaved: Date()
        )
        if let index = monthlyHistory.firstIndex(where: { $0.monthKey == key }) {
            monthlyHistory[index] = record
        } else {
            monthlyHistory.append(record)
        }
        monthlyHistory.sort { $0.monthKey > $1.monthKey }
        saveHistory()
    }

    // MARK: - Persistence (Device Storage)

    private static let currentFile = "current_subscriptions.json"
    private static let historyFile = "monthly_history.json"

    private static var storageDirectory: URL {
        URL.documentsDirectory
    }

    init() {
        loadCurrentMonth()
        loadHistory()
    }

    private func loadCurrentMonth() {
        let url = Self.storageDirectory.appending(path: Self.currentFile)
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([Subscription].self, from: data) else { return }
        currentSubscriptions = decoded
    }

    private func saveCurrentMonth() {
        let url = Self.storageDirectory.appending(path: Self.currentFile)
        guard let data = try? JSONEncoder().encode(currentSubscriptions) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    private func loadHistory() {
        let url = Self.storageDirectory.appending(path: Self.historyFile)
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([MonthlyRecord].self, from: data) else { return }
        monthlyHistory = decoded
    }

    private func saveHistory() {
        let url = Self.storageDirectory.appending(path: Self.historyFile)
        guard let data = try? JSONEncoder().encode(monthlyHistory) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
    }

    // MARK: - Helpers

    static func monthKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: date)
    }

    static func displayName(for monthKey: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        guard let date = formatter.date(from: monthKey) else { return monthKey }
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

// MARK: - Chart Data Model

struct MonthChartEntry: Identifiable {
    let id = UUID()
    let month: String
    let cost: Double
    let isCurrent: Bool
}
