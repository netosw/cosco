//
//  SalesViews.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
import SwiftData

struct SaleCreationView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let item: Item
    
    @State private var salePrice: Decimal = 0.0
    @State private var saleDate: Date = Date()
    @State private var notes: String = ""
    
    // Computed values for preview
    var commissionAmt: Decimal {
        salePrice * Decimal(item.commissionRate)
    }
    
    var payoutAmt: Decimal {
        salePrice - commissionAmt
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    Text(item.name)
                    Text("Asking Price: \(item.askingPrice.formatted(.currency(code: "USD").presentation(.narrow)))")
                        .foregroundStyle(.secondary)
                    Text("Commission Rate: \(item.commissionRate.formatted(.percent))")
                        .foregroundStyle(.secondary)
                }
                
                Section("Sale Details") {
                    TextField("Final Sale Price", value: $salePrice, format: .currency(code: "USD").presentation(.narrow))
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
                    DatePicker("Date of Sale", selection: $saleDate, displayedComponents: [.date])
                }
                
                Section("Summary") {
                    HStack {
                        Text("Commission")
                        Spacer()
                        Text(commissionAmt.formatted(.currency(code: "USD").presentation(.narrow)))
                            .foregroundStyle(.red)
                    }
                    
                    HStack {
                        Text("Payout to Supplier")
                        Spacer()
                        Text(payoutAmt.formatted(.currency(code: "USD").presentation(.narrow)))
                            .foregroundStyle(.green)
                            .bold()
                    }
                }
            }
            .navigationTitle("Record Sale")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm Sale") {
                        recordSale()
                        dismiss()
                    }
                    .disabled(salePrice <= 0)
                }
            }
            .onAppear {
                salePrice = item.askingPrice
            }
            .toolbarBackground(.hidden)
        }
        #if os(macOS)
        .frame(minWidth: 400, minHeight: 400)
        #endif
    }
    
    private func recordSale() {
        // Create Sale
        let sale = Sale(item: item, salePrice: salePrice)
        sale.saleDate = saleDate
        // Additional properties if needed
        
        // Update Item
        item.status = .sold
        item.sale = sale
        
        modelContext.insert(sale)
        
        // Ensure UI updates by modifying item
        item.status = .sold 
    }
}

struct SalesHistoryView: View {
    @Query(sort: \Sale.saleDate, order: .reverse) private var sales: [Sale]
    
    var body: some View {
        List {
            ForEach(sales) { sale in
                HStack {
                    VStack(alignment: .leading) {
                        Text(sale.item?.name ?? "Unknown Item")
                            .foregroundStyle(Color.textPrimary)
                        Text(sale.saleDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing) {
                        Text(sale.salePrice.formatted(.currency(code: "USD").presentation(.narrow)))
                            .bold()
                            .foregroundStyle(Color.textPrimary)
                        
                        Text("Com: \(sale.commissionAmt.formatted(.currency(code: "USD").presentation(.narrow)))")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .glassCard()
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("Sales History")
        .overlay {
            if sales.isEmpty {
                ContentUnavailableView("No Sales Yet", systemImage: "dollarsign.circle", description: Text("Sales will appear here once you sell items from inventory."))
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .toolbarBackground(.hidden)
    }
}
