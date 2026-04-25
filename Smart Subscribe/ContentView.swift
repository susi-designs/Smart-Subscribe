//
//  ContentView.swift
//  Smart Subscribe
//
//  Created by Rama Lakshmi on 4/25/26.
//

import SwiftUI

struct ContentView: View {
    @State private var store = SubscriptionStore()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Dashboard", systemImage: "house.fill", value: 0) {
                DashboardView(store: store)
            }

            Tab("Edit", systemImage: "square.and.pencil", value: 1) {
                SetMonthView(store: store)
            }

            Tab("History", systemImage: "clock.arrow.circlepath", value: 2) {
                HistoryView(store: store)
            }
        }
    }
}

#Preview {
    ContentView()
}
