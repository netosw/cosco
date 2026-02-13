//
//  SupplierViews.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
import SwiftData

struct SupplierListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Supplier.name) private var suppliers: [Supplier]
    @State private var showingAddSheet = false
    
    var body: some View {
        VStack {
            if suppliers.isEmpty {
                ContentUnavailableView("No Suppliers", systemImage: "person.2", description: Text("Add a supplier to get started."))
                    .foregroundStyle(Color.textSecondary)
            } else {
                List {
                    ForEach(suppliers) { supplier in
                        NavigationLink(destination: SupplierDetailView(supplier: supplier)) {
                            VStack(alignment: .leading) {
                                Text(supplier.name)
                                    .font(.headline)
                                    .foregroundStyle(Color.textPrimary)
                                Text(supplier.contactInfo)
                                    .font(.caption)
                                    .foregroundStyle(Color.textSecondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteSuppliers)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Suppliers")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingAddSheet = true }) {
                    Label("Add Supplier", systemImage: "plus")
                }
            }
        }
        .toolbarBackground(.hidden)
        .sheet(isPresented: $showingAddSheet) {
            NavigationStack {
                SupplierFormView()
            }
        }
    }
    
    private func deleteSuppliers(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(suppliers[index])
            }
        }
    }
}

struct SupplierDetailView: View {
    let supplier: Supplier
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingStatement = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Card
                VStack(alignment: .leading) {
                    Text(supplier.name)
                        .font(.title)
                        .bold()
                        .foregroundStyle(Color.textPrimary)
                    Text(supplier.contactInfo)
                        .font(.body)
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard()
                
                Divider().background(Color.black.opacity(0.1))
                
                // Stats
                VStack(spacing: 15) {
                    HStack(spacing: 15) {
                        NavigationLink(destination: InventoryListView(status: .sold, supplier: supplier)) {
                            SupplierStatCard(title: "Sold (Pending)", value: pendingPayoutAmount.formatted(.currency(code: "USD").presentation(.narrow)), color: .orange)
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: InventoryListView(status: .paid, supplier: supplier)) {
                            SupplierStatCard(title: "Total Paid", value: totalPaidAmount.formatted(.currency(code: "USD").presentation(.narrow)), color: .blue)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    SupplierInventoryOverview(
                        supplier: supplier,
                        availableCount: availableItemsCount,
                        reservedCount: reservedItemsCount,
                        soldCount: soldOnlyItemsCount,
                        paidCount: paidItemsCount
                    )
                }
                
                Text("Item History")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(Color.textPrimary)
                
                VStack(spacing: 10) {
                    if let items = supplier.items, !items.isEmpty {
                        ForEach(items.sorted(by: { $0.dateReceived > $1.dateReceived })) { item in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(item.name)
                                        .foregroundStyle(Color.textPrimary)
                                    StatusBadge(status: item.status)
                                }
                                Spacer()
                                Text(item.askingPrice, format: .currency(code: "USD").presentation(.narrow))
                                    .foregroundStyle(Color.textPrimary)
                            }
                            .padding(.vertical, 8)
                            Divider().background(Color.black.opacity(0.05))
                        }
                    } else {
                        Text("No items recorded.")
                            .foregroundStyle(Color.textSecondary)
                            .padding()
                    }
                }
                .padding()
                .glassCard()
                
                if let payouts = supplier.payouts, !payouts.isEmpty {
                    Text("Payout History")
                        .font(.title2)
                        .bold()
                        .foregroundStyle(Color.textPrimary)
                    
                    VStack(spacing: 10) {
                        ForEach(payouts.sorted(by: { $0.paymentDate > $1.paymentDate })) { payout in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(payout.paymentDate.formatted(date: .abbreviated, time: .omitted))
                                        .foregroundStyle(Color.textPrimary)
                                    Text(payout.notes)
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer()
                                Text(payout.amount, format: .currency(code: "USD").presentation(.narrow))
                                    .bold()
                                    .foregroundStyle(.green)
                            }
                            .padding(.vertical, 8)
                            Divider().background(Color.black.opacity(0.05))
                        }
                    }
                    .padding()
                    .glassCard()
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle(supplier.name)
        #if os(iOS)
        .navigationBarBackButtonHidden(true)
        #endif
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button(action: { dismiss() }) {
                    Label("Back", systemImage: "chevron.left")
                }
                #if os(iOS)
                .labelStyle(.titleAndIcon)
                #endif
            }
            ToolbarItem(placement: .primaryAction) {
                HStack {
                    Button {
                        showingStatement = true
                    } label: {
                        Label("Statement", systemImage: "doc.text")
                    }
                    
                    Button("Edit") {
                        showingEditSheet = true
                    }
                }
            }
        }
        .toolbarBackground(.hidden)
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                SupplierFormView(supplierToEdit: supplier)
            }
        }
        .sheet(isPresented: $showingStatement) {
            SupplierStatementView(supplier: supplier)
        }
    }
    
    // Helper stats
    var pendingPayoutAmount: Decimal {
        supplier.items?.filter { $0.status == .sold }.reduce(0) { $0 + ($1.sale?.payoutAmt ?? 0) } ?? 0
    }
    
    var totalPaidAmount: Decimal {
        supplier.payouts?.reduce(0) { $0 + $1.amount } ?? 0
    }
    
    var soldItemsCount: Int {
        supplier.items?.filter { $0.status == .sold || $0.status == .paid }.count ?? 0
    }
    
    var availableItemsCount: Int {
        supplier.items?.filter { $0.status == .available }.count ?? 0
    }
    
    var reservedItemsCount: Int {
        supplier.items?.filter { $0.status == .reserved }.count ?? 0
    }
    
    var soldOnlyItemsCount: Int {
        supplier.items?.filter { $0.status == .sold }.count ?? 0
    }
    
    var paidItemsCount: Int {
        supplier.items?.filter { $0.status == .paid }.count ?? 0
    }
}

struct SupplierStatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
                Text(value)
                    .font(.headline)
                    .bold()
                    .foregroundStyle(color)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(Color.textSecondary.opacity(0.5))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .glassCard()
    }
}

struct SupplierInventoryOverview: View {
    let supplier: Supplier
    let availableCount: Int
    let reservedCount: Int
    let soldCount: Int
    let paidCount: Int
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                InventoryStatItem(title: "Available", count: availableCount, color: .green, destination: InventoryListView(status: .available, supplier: supplier))
                Divider()
                InventoryStatItem(title: "Reserved", count: reservedCount, color: .purple, destination: InventoryListView(status: .reserved, supplier: supplier))
            }
            Divider()
            HStack(spacing: 0) {
                InventoryStatItem(title: "Sold", count: soldCount, color: .orange, destination: InventoryListView(status: .sold, supplier: supplier))
                Divider()
                InventoryStatItem(title: "Paid", count: paidCount, color: .blue, destination: InventoryListView(status: .paid, supplier: supplier))
            }
        }
        .background(Color(red: 241/255, green: 241/255, blue: 241/255))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.black.opacity(0.05), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

struct InventoryStatItem<Destination: View>: View {
    let title: String
    let count: Int
    let color: Color
    let destination: Destination
    
    var body: some View {
        NavigationLink(destination: destination) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(Color.textSecondary)
                Text("\(count)")
                    .font(.title3)
                    .bold()
                    .foregroundStyle(color)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct SupplierFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var supplierToEdit: Supplier?
    
    @State private var name = ""
    @State private var shortName = ""
    @State private var contactInfo = ""
    
    var isEditing: Bool { supplierToEdit != nil }
    
    var body: some View {
        VStack(spacing: 0) {
            Form {
                Section {
                    TextField("Supplier Name", text: $name, prompt: Text("e.g. Ernesto Galindo Rojo"))
                        .onChange(of: name) { _, newValue in
                            if !isEditing || shortName.isEmpty {
                                shortName = Supplier.generateShortName(from: newValue)
                            }
                        }
                    
                    TextField("Contact Details", text: $contactInfo, prompt: Text("Phone or Email"))
                } header: {
                    Text("Basic Info")
                }
                
                Section {
                    HStack {
                        Text("Abbreviation")
                        Spacer()
                        TextField("EGR", text: $shortName)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.roundedBorder)
                    }
                } header: {
                    Text("Tracking ID")
                } footer: {
                    Text("The abbreviation will be shown on inventory items for quick identification.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        #if os(macOS)
        .frame(minWidth: 450, minHeight: 320)
        #endif
        .navigationTitle(isEditing ? "Edit Supplier" : "New Supplier")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    save()
                    dismiss()
                }
                .disabled(name.isEmpty || shortName.isEmpty)
            }
        }
        .toolbarBackground(.hidden)
        .onAppear {
            if let supplier = supplierToEdit {
                name = supplier.name
                shortName = supplier.shortName
                contactInfo = supplier.contactInfo
            }
        }
    }
    
    private func save() {
        if let supplier = supplierToEdit {
            supplier.name = name
            supplier.shortName = shortName
            supplier.contactInfo = contactInfo
        } else {
            let newSupplier = Supplier(name: name, contactInfo: contactInfo)
            newSupplier.shortName = shortName
            modelContext.insert(newSupplier)
        }
    }
}

struct SupplierStatementView: View {
    @Environment(\.dismiss) private var dismiss
    let supplier: Supplier
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 30) {
                        // Header
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Bazaar Management System")
                                .font(.headline)
                            Text("Supplier Statement")
                                .font(.largeTitle.bold())
                            
                            Divider()
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("Supplier:")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary)
                                    Text(supplier.name)
                                        .font(.title3.bold())
                                    Text(supplier.contactInfo)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text("Date:")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary)
                                    Text(Date().formatted(date: .long, time: .omitted))
                                }
                            }
                        }
                        
                        // Summary Section
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Summary")
                                .font(.headline)
                            
                            HStack {
                                Text("Total Items Sold:")
                                Spacer()
                                Text("\(soldItems.count)")
                            }
                            HStack {
                                Text("Total Sales Value:")
                                Spacer()
                                Text(totalSales.formatted(.currency(code: "USD").presentation(.narrow)))
                            }
                            HStack {
                                Text("Total Commission Deducted:")
                                Spacer()
                                Text(totalCommission.formatted(.currency(code: "USD").presentation(.narrow)))
                                    .foregroundStyle(.red)
                            }
                            Divider()
                            HStack {
                                Text("Net Payout Due:")
                                    .font(.headline)
                                Spacer()
                                Text(netPayout.formatted(.currency(code: "USD").presentation(.narrow)))
                                    .font(.headline)
                                    .foregroundStyle(.green)
                            }
                        }
                        .padding()
                        .background(Color.black.opacity(0.05))
                        .cornerRadius(10)
                        
                        // Item Details Table
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Sold Items Details")
                                .font(.headline)
                            
                            Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 10) {
                                GridRow {
                                    Text("Item").bold()
                                    Text("Sale Date").bold()
                                    Text("Price").bold()
                                    Text("Net Payout").bold()
                                }
                                Divider()
                                
                                ForEach(soldItems) { item in
                                    GridRow {
                                        Text(item.name)
                                        Text(item.sale?.saleDate.formatted(date: .abbreviated, time: .omitted) ?? "-")
                                        Text(item.sale?.salePrice.formatted(.currency(code: "USD").presentation(.narrow)) ?? "-")
                                        Text(item.sale?.payoutAmt.formatted(.currency(code: "USD").presentation(.narrow)) ?? "-")
                                    }
                                }
                            }
                        }
                    }
                    .padding(40)
                }
            }
            .navigationTitle("Statement")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        // In a real app, this would trigger PDF export or printing
                    } label: {
                        Label("Print", systemImage: "printer")
                    }
                }
            }
        }
    }
    
    var soldItems: [Item] {
        supplier.items?.filter { $0.status == .sold || $0.status == .paid }.sorted(by: { $0.sale?.saleDate ?? Date() > $1.sale?.saleDate ?? Date() }) ?? []
    }
    
    var totalSales: Decimal {
        soldItems.reduce(0) { $0 + ($1.sale?.salePrice ?? 0) }
    }
    
    var totalCommission: Decimal {
        soldItems.reduce(0) { $0 + ($1.sale?.commissionAmt ?? 0) }
    }
    
    var netPayout: Decimal {
        soldItems.reduce(0) { $0 + ($1.sale?.payoutAmt ?? 0) }
    }
}
