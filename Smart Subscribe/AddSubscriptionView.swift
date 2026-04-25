//
//  AddSubscriptionView.swift
//  Smart Subscribe
//

import SwiftUI

struct AddSubscriptionView: View {
    @Environment(\.dismiss) private var dismiss
    var store: SubscriptionStore

    @State private var selectedCategory: SubscriptionCategory = .streaming
    @State private var selectedService: String = ""
    @State private var customName: String = ""
    @State private var monthlyCost: String = ""
    @State private var useCustomName = false
    @State private var selectedMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())

    private var serviceName: String {
        useCustomName ? customName : selectedService
    }

    private var isValid: Bool {
        !serviceName.trimmingCharacters(in: .whitespaces).isEmpty && (Double(monthlyCost) ?? 0) > 0
    }

    private var yearRange: [Int] {
        let current = Calendar.current.component(.year, from: Date())
        return Array((current - 2)...(current + 1))
    }

    private var selectedMonthKey: String {
        String(format: "%04d-%02d", selectedYear, selectedMonth)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(SubscriptionCategory.allCases) { category in
                            Label(category.rawValue, systemImage: category.systemImage)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedCategory) {
                        selectedService = ""
                        customName = ""
                    }
                }

                Section("Service") {
                    Toggle("Enter custom name", isOn: $useCustomName)

                    if useCustomName {
                        TextField("Service name", text: $customName)
                            .textInputAutocapitalization(.words)
                    } else {
                        Picker("Service", selection: $selectedService) {
                            Text("Select a service").tag("")
                            ForEach(selectedCategory.suggestedServices, id: \.self) { service in
                                Text(service).tag(service)
                            }
                        }
                    }
                }

                Section("Monthly Cost") {
                    HStack {
                        Text("$")
                        TextField("0.00", text: $monthlyCost)
                            .keyboardType(.decimalPad)
                    }
                }

                Section("Month & Year") {
                    Picker("Month", selection: $selectedMonth) {
                        ForEach(1...12, id: \.self) { month in
                            Text(Calendar.current.monthSymbols[month - 1]).tag(month)
                        }
                    }
                    Picker("Year", selection: $selectedYear) {
                        ForEach(yearRange, id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }
                }
            }
            .navigationTitle("Add Subscription")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let subscription = Subscription(
                            name: serviceName.trimmingCharacters(in: .whitespaces),
                            category: selectedCategory,
                            monthlyCost: Double(monthlyCost) ?? 0
                        )
                        store.add(subscription, forMonthKey: selectedMonthKey)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
