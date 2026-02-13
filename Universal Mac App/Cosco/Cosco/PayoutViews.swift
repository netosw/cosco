//
//  PayoutViews.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
import SwiftData

struct PayoutDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.dateReceived) private var allItems: [Item]
    
    var soldItems: [Item] {
        allItems.filter { $0.status == .sold }
    }
    
    // Group items by Supplier
    var itemsBySupplier: [UUID: [Item]] {
        Dictionary(grouping: soldItems, by: { $0.supplier?.id ?? UUID() })
    }
    
    // Get unique suppliers who have sold items
    var suppliersWithPendingPayouts: [Supplier] {
        // This is inefficient but functional for MVP. Ideally we'd query suppliers.
        // For now, we extract from the items.
        var uniqueSuppliers: [Supplier] = []
        var seenIds: Set<UUID> = []
        for item in soldItems {
            if let supplier = item.supplier, !seenIds.contains(supplier.id) {
                uniqueSuppliers.append(supplier)
                seenIds.insert(supplier.id)
            }
        }
        return uniqueSuppliers.sorted(by: { $0.name < $1.name })
    }
    
    var body: some View {
        VStack {
            if suppliersWithPendingPayouts.isEmpty {
                 ContentUnavailableView("No Pending Payouts", systemImage: "checkmark.circle", description: Text("All sold items have been paid."))
                    .foregroundStyle(Color.textSecondary)
            } else {
                List {
                    ForEach(suppliersWithPendingPayouts) { supplier in
                        let items = itemsBySupplier[supplier.id] ?? []
                        let totalOwed = items.reduce(Decimal(0)) { $0 + ($1.sale?.payoutAmt ?? 0) }
                        
                        ZStack {
                            NavigationLink(destination: PayoutProcessingView(supplier: supplier, items: items)) {
                                EmptyView()
                            }
                            .opacity(0)
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(supplier.name)
                                        .font(.headline)
                                        .foregroundStyle(Color.textPrimary)
                                    Text("\(items.count) item(s) sold")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer()
                                    Text(totalOwed.formatted(.currency(code: "USD").presentation(.narrow)))
                                    .bold()
                                    .foregroundStyle(.green)
                                
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(Color.textSecondary)
                                    .padding(.leading, 8)
                            }
                            .glassCard()
                        }
                        .padding(.vertical, 4)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Accounts Payable")
        .toolbarBackground(.hidden)
    }
}

struct PayoutProcessingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let supplier: Supplier
    let items: [Item]
    
    @State private var selectedItems: Set<Item> = []
    
    var totalSelectedAmount: Decimal {
        selectedItems.reduce(Decimal(0)) { $0 + ($1.sale?.payoutAmt ?? 0) }
    }
    
    var body: some View {
        VStack {
            List(items, selection: $selectedItems) { item in
                HStack {
                    Image(systemName: selectedItems.contains(item) ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selectedItems.contains(item) ? .green : .gray)
                    
                    VStack(alignment: .leading) {
                        Text(item.name)
                            .foregroundStyle(Color.textPrimary)
                        Text(item.sale?.saleDate.formatted(date: .abbreviated, time: .omitted) ?? "-")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                    
                    Spacer()
                    
                    Text(item.sale?.payoutAmt.formatted(.currency(code: "USD").presentation(.narrow)) ?? "$0.00")
                        .foregroundStyle(Color.textPrimary)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if selectedItems.contains(item) {
                        selectedItems.remove(item)
                    } else {
                        selectedItems.insert(item)
                    }
                }
                .glassCard()
                .padding(.vertical, 4)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            .scrollContentBackground(.hidden)
            
            // Total Bar
            VStack(spacing: 15) {
                HStack {
                    Text("Total Selected")
                        .font(.headline)
                        .foregroundStyle(Color.textPrimary)
                    Spacer()
                    Text(totalSelectedAmount.formatted(.currency(code: "USD").presentation(.narrow)))
                        .font(.title2)
                        .bold()
                        .foregroundStyle(.green)
                }
                
                Button(action: processPayout) {
                    Text("Process Payout")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .disabled(selectedItems.isEmpty)
                .opacity(selectedItems.isEmpty ? 0.5 : 1)
            }
            .padding()
            .glassCard()
        }
        .navigationTitle("Pay \(supplier.name)")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        #if os(iOS)
        .toolbarBackground(.hidden, for: .navigationBar)
        #endif

    }
    
    private func processPayout() {
        let itemsList = Array(selectedItems)
        
        // 1. Create Payout
        // We need Sales objects
        // Assuming Item has a Sale object.
        let sales = itemsList.compactMap { $0.sale }
        
        let payout = Payout(supplier: supplier, amount: totalSelectedAmount, notes: "Payout for \(itemsList.count) items", sales: sales)
        modelContext.insert(payout)
        
        // 2. Update Items status to Paid
        for item in itemsList {
            item.status = .paid
        }
        
        // 3. Dismiss
        dismiss()
    }
}
