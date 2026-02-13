//
//  ContentView.swift
//  Cosco
//
//  Created by Ernesto Rojo on 25/01/26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        Group {
            #if os(macOS)
            SideBarView()
            #else
            TabBarView()
            #endif
        }
        .liquidGlassBackground()
        .preferredColorScheme(.light) // Force light mode for standard controls (List text, headers)
    }
}

struct SideBarView: View {
    var body: some View {
        NavigationSplitView {
            List {
                NavigationLink(destination: DashboardView()) {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }
                
                Section("Management") {
                    NavigationLink(destination: SupplierListView()) {
                        Label("Suppliers", systemImage: "person.2.fill")
                    }
                    NavigationLink(destination: InventoryListView()) {
                        Label("Inventory", systemImage: "cube.box.fill")
                    }
                    NavigationLink(destination: CategoryManagementView()) {
                        Label("Categories", systemImage: "tag.fill")
                    }
                }
                
                Section("Finance") {
                    NavigationLink(destination: SalesHistoryView()) {
                        Label("Sales", systemImage: "dollarsign.circle.fill")
                    }
                    NavigationLink(destination: PayoutDashboardView()) {
                        Label("Payouts", systemImage: "creditcard.fill")
                    }
                    NavigationLink(destination: ReportsView()) {
                        Label("Reports", systemImage: "doc.text.fill")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(red: 241/255, green: 241/255, blue: 241/255))
            .navigationTitle("Cosco Bazaar")
            .navigationSplitViewColumnWidth(min: 200, ideal: 220)
        } detail: {
            DashboardView()
        }
        .toolbarBackground(.hidden)
    }
}

struct TabBarView: View {
    var body: some View {
        TabView {
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Label("Dashboard", systemImage: "chart.bar.fill")
            }
            
            NavigationStack {
                SupplierListView()
            }
            .tabItem {
                Label("Suppliers", systemImage: "person.2.fill")
            }
            
            NavigationStack {
                InventoryListView()
            }
            .tabItem {
                Label("Inventory", systemImage: "cube.box.fill")
            }
            
            NavigationStack {
                CategoryManagementView()
            }
            .tabItem {
                Label("Categories", systemImage: "tag.fill")
            }
            
            NavigationStack {
                SalesHistoryView()
            }
            .tabItem {
                Label("Sales", systemImage: "dollarsign.circle.fill")
            }
            
            NavigationStack {
                PayoutDashboardView()
            }
            .tabItem {
                Label("Payouts", systemImage: "creditcard.fill")
            }
            
            NavigationStack {
                ReportsView()
            }
            .tabItem {
                Label("Reports", systemImage: "doc.text.fill")
            }
        }
    }
}

struct DashboardView: View {
    @Query private var items: [Item]
    @Query private var sales: [Sale]
    
    var totalInventoryCount: Int {
        items.count
    }
    
    var monthsSales: Decimal {
        // Simple functional approach: sum all sales for now (or filter by date if needed)
        // For MVP "Month's Sales" -> All Sales or filtered
        let calendar = Calendar.current
        let now = Date()
        let currentMonthSales = sales.filter { 
            calendar.isDate($0.saleDate, equalTo: now, toGranularity: .month)
        }
        return currentMonthSales.reduce(Decimal(0)) { $0 + $1.salePrice }
    }
    
    var pendingPayouts: Decimal {
        // Items that are sold but not paid
        let soldItems = items.filter { $0.status == .sold }
        return soldItems.reduce(Decimal(0)) { $0 + ($1.sale?.payoutAmt ?? 0) }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Dashboard")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(Color.textPrimary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 20)], spacing: 20) {
                    KpiCard(title: "Total Inventory", value: "\(totalInventoryCount)", icon: "cube.box")
                    KpiCard(title: "Month's Sales", value: monthsSales.formatted(.currency(code: "USD").presentation(.narrow)), icon: "dollarsign")
                    KpiCard(title: "Pending Payouts", value: pendingPayouts.formatted(.currency(code: "USD").presentation(.narrow)), icon: "exclamationmark.triangle")
                }
                
                Spacer()
            }
            .padding()
        }
        .toolbarBackground(.hidden)
    }
}

struct KpiCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Color.textSecondary)
                Spacer()
            }
            .padding(.bottom, 5)
            
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(Color.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 120)
        .glassCard()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Supplier.self, Item.self, Sale.self, Payout.self], inMemory: true)
}
