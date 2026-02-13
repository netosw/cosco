//
//  InventoryViews.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
import SwiftData
import PhotosUI

struct InventoryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.dateReceived, order: .reverse) private var items: [Item]
    
    // Filters
    // Filters
    @Query(sort: \ItemCategory.name) private var categories: [ItemCategory]
    @Query(sort: \Supplier.name) private var suppliers: [Supplier]
    
    @State private var filterStatus: ItemStatus? = nil // nil = All
    @State private var filterLocation: Bool? = nil // nil = All, true = In Store, false = With Supplier
    @State private var selectedCategories: Set<ItemCategory> = []
    @State private var selectedSuppliers: Set<UUID> = []
    
    @State private var showingAddSheet = false
    @State private var supplierSearchText = ""
    
    init(status: ItemStatus? = nil, supplier: Supplier? = nil) {
        _filterStatus = State(initialValue: status)
        if let supplier {
            _selectedSuppliers = State(initialValue: [supplier.id])
        }
    }
    
    var filteredItems: [Item] {
        var result = items
        if let status = filterStatus {
            result = result.filter { $0.status == status }
        }
        if let location = filterLocation {
            result = result.filter { $0.isInStore == location }
        }
        if !selectedCategories.isEmpty {
            result = result.filter { $0.category != nil && selectedCategories.contains($0.category!) }
        }
        if !selectedSuppliers.isEmpty {
            result = result.filter { $0.supplier != nil && selectedSuppliers.contains($0.supplier!.id) }
        }
        return result
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Filter Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    FilterChip(title: "All", isSelected: filterStatus == nil) { filterStatus = nil }
                    FilterChip(title: "Available", isSelected: filterStatus == .available) { filterStatus = .available }
                    FilterChip(title: "Sold", isSelected: filterStatus == .sold) { filterStatus = .sold }
                    FilterChip(title: "Reserved", isSelected: filterStatus == .reserved) { filterStatus = .reserved }
                    FilterChip(title: "Paid", isSelected: filterStatus == .paid) { filterStatus = .paid }
                    
                    Text("|")
                        .foregroundStyle(Color.gray.opacity(0.3))
                        .padding(.horizontal, 4)
                    
                    // Location Filter
                    FilterChip(title: "In Store", isSelected: filterLocation == true) { 
                        filterLocation = (filterLocation == true ? nil : true)
                    }
                    FilterChip(title: "With Supplier", isSelected: filterLocation == false) { 
                        filterLocation = (filterLocation == false ? nil : false)
                    }
                    
                    Text("|")
                        .foregroundStyle(Color.gray.opacity(0.3))
                        .padding(.horizontal, 4)

                    
                    // Categories Filter
                    Menu {
                        ForEach(categories) { category in
                            Toggle(category.name, isOn: Binding(
                                get: { selectedCategories.contains(category) },
                                set: { isSelected in
                                    if isSelected {
                                        selectedCategories.insert(category)
                                    } else {
                                        selectedCategories.remove(category)
                                    }
                                }
                            ))
                        }
                    } label: {
                        FilterChipLabel(title: "Categories", isSelected: !selectedCategories.isEmpty)
                    }
                    .menuStyle(.button)
                    .buttonStyle(.plain)
                    
                    // Suppliers Filter
                    Menu {
                        ForEach(suppliers) { supplier in
                            Toggle(supplier.name, isOn: Binding(
                                get: { selectedSuppliers.contains(supplier.id) },
                                set: { isSelected in
                                    if isSelected {
                                        selectedSuppliers.insert(supplier.id)
                                    } else {
                                        selectedSuppliers.remove(supplier.id)
                                    }
                                }
                            ))
                        }
                    } label: {
                        FilterChipLabel(title: "Suppliers", isSelected: !selectedSuppliers.isEmpty)
                    }
                    .menuStyle(.button)
                    .buttonStyle(.plain)
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }
            
            if filteredItems.isEmpty {
                VStack {
                    Spacer()
                    ContentUnavailableView("No Items", systemImage: "cube.box", description: Text("No items found matching the current filter."))
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredItems) { item in
                        ZStack {
                            NavigationLink(destination: ItemDetailView(item: item)) {
                                EmptyView()
                            }
                            .opacity(0)
                            
                            
                            HStack {
                                VStack(alignment: .leading) {
                                    Text("\(item.name) [\(item.supplier?.shortName ?? "??")]")
                                        .font(.headline)
                                        .foregroundStyle(Color.textPrimary)
                                    Text(item.supplier?.name ?? "Unknown Supplier")
                                        .font(.caption)
                                        .foregroundStyle(Color.textSecondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text(item.askingPrice.formatted(.currency(code: "USD").presentation(.narrow)))
                                        .bold()
                                        .foregroundStyle(Color.textPrimary)
                                    StatusBadge(status: item.status)
                                }
                                
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(Color.textSecondary)
                                    .padding(.leading, 8)
                            }
                            .glassCard()
                        }
                        .padding(.vertical, 2)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
                    }
                    .onDelete(perform: deleteItems)
                }
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("Inventory")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingAddSheet = true }) {
                    Label("Add Item", systemImage: "plus")
                }
            }
        }
        .toolbarBackground(.hidden)
        .sheet(isPresented: $showingAddSheet) {
            NavigationStack {
                ItemFormView()
            }
        }
        .onAppear {
            seedInitialCategories()
        }
    }
    
    private func seedInitialCategories() {
        if categories.isEmpty {
            let defaults = [
                ItemCategory(name: "General", commissionRate: 0.30),
                ItemCategory(name: "Furniture", commissionRate: 0.20),
                ItemCategory(name: "Clothing", commissionRate: 0.25)
            ]
            for cat in defaults {
                modelContext.insert(cat)
            }
        }
    }
    
    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredItems[index])
            }
        }
    }
}

struct FilterChipLabel: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(.subheadline)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.black.opacity(0.05))
            .foregroundStyle(isSelected ? Color.blue : Color.textSecondary)
            .clipShape(Capsule())
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            FilterChipLabel(title: title, isSelected: isSelected)
        }
        .buttonStyle(.plain)
    }
}

struct StatusBadge: View {
    let status: ItemStatus
    
    var color: Color {
        switch status {
        case .available: return .green
        case .sold: return .orange
        case .paid: return .blue
        case .returned: return .red
        case .reserved: return .purple
        }
    }
    
    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .bold()
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.2))
            .foregroundStyle(color)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(color.opacity(0.5), lineWidth: 1)
            )
    }
}

struct ItemDetailView: View {
    let item: Item
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingSaleSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Photo
                if let data = item.photoData {
                    PlatformImageView(data: data)
                        .scaledToFill()
                        .frame(height: 250)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .clipped()
                } else {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.black.opacity(0.03))
                        .frame(height: 250)
                        .frame(maxWidth: .infinity)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 40))
                                .foregroundStyle(Color.textSecondary.opacity(0.3))
                        )
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(item.name)
                            .font(.title)
                            .bold()
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        StatusBadge(status: item.status)
                    }
                    
                    Text(item.askingPrice, format: .currency(code: "USD").presentation(.narrow))
                        .font(.title2)
                        .foregroundStyle(Color.textPrimary.opacity(0.9))
                    
                    Text(item.details)
                        .font(.body)
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard()
                
                VStack(alignment: .leading, spacing: 10) {
                    DetailRow(label: "Location", value: item.isInStore ? "In Store" : "With Supplier")
                    DetailRow(label: "Supplier", value: item.supplier?.name ?? "-")
                    DetailRow(label: "Category", value: item.category?.name ?? "Uncategorized")
                    DetailRow(label: "Commission Rate", value: item.commissionRate.formatted(.percent))
                    DetailRow(label: "Received Date", value: item.dateReceived.formatted(date: .abbreviated, time: .omitted))
                }
                .glassCard()
                
                if let sale = item.sale {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Sale Details")
                            .font(.headline)
                            .foregroundStyle(Color.textPrimary)
                        
                        DetailRow(label: "Sold Date", value: sale.saleDate.formatted(date: .abbreviated, time: .omitted))
                        DetailRow(label: "Sale Price", value: sale.salePrice.formatted(.currency(code: "USD").presentation(.narrow)))
                        DetailRow(label: "Commission", value: sale.commissionAmt.formatted(.currency(code: "USD").presentation(.narrow)))
                        DetailRow(label: "Payout Due", value: sale.payoutAmt.formatted(.currency(code: "USD").presentation(.narrow)))
                    }

                    .glassCard()
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Item Details")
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
                    Button(action: { showingEditSheet = true }) {
                        Label("Edit", systemImage: "pencil")
                    }
                    
                    
                    if item.status == .available || item.status == .reserved {
                        Button("Sell") {
                            showingSaleSheet = true
                        }
                    }
                    
                    if item.status == .available {
                        Button("Reserve") {
                            item.status = .reserved
                        }
                    } else if item.status == .reserved {
                        Button("Unreserve") {
                            item.status = .available
                        }
                    }
                }
            }
        }
        .toolbarBackground(.hidden)
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                ItemFormView(itemToEdit: item)
            }
        }
        .sheet(isPresented: $showingSaleSheet) {
            SaleCreationView(item: item)
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .foregroundStyle(Color.textPrimary)
                .bold()
        }
    }
}

struct ItemFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    var itemToEdit: Item?
    
    // Fields
    @State private var name = ""
    @State private var details = ""
    @State private var selectedCategory: ItemCategory?
    @State private var askingPrice: Decimal?
    @State private var isInStore: Bool = true
    @State private var commissionRate: Double = 0.0
    @State private var status: ItemStatus = .available
    @State private var showingPaidWarning = false
    
    // Selection
    @Query(sort: \Supplier.name) private var suppliers: [Supplier]
    @Query(sort: \ItemCategory.name) private var categories: [ItemCategory]
    @State private var selectedSupplier: Supplier?
    
    // Photo
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedPhotoData: Data?
    
    var isEditing: Bool { itemToEdit != nil }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Photo Section
                VStack(spacing: 12) {
                    if let data = selectedPhotoData {
                        PlatformImageView(data: data)
                            .scaledToFill()
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .clipped()
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .stroke(Color.black.opacity(0.1), lineWidth: 1)
                            )
                        
                        HStack {
                            Button(action: { }) {
                                PhotosPicker(selection: $selectedItem, matching: .images) {
                                    Label("Change Photo", systemImage: "arrow.triangle.2.circlepath")
                                        .foregroundStyle(Color.textSecondary)
                                }
                            }
                            .buttonStyle(.bordered)
                            .tint(Color.textSecondary)
                            
                            Spacer()
                            
                            Button(role: .destructive, action: {
                                selectedItem = nil
                                selectedPhotoData = nil
                            }) {
                                Label("Remove", systemImage: "trash")
                            }
                            .buttonStyle(.bordered)
                        }
                    } else {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            VStack(spacing: 12) {
                                Image(systemName: "camera")
                                    .font(.system(size: 30))
                                Text("Add Item Photo")
                                    .font(.headline)
                            }
                            .frame(height: 150)
                            .frame(maxWidth: .infinity)
                            .background(Color.black.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .overlay(
                                RoundedRectangle(cornerRadius: 15)
                                    .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [5]))
                                    .foregroundStyle(Color.black.opacity(0.1))
                            )
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(Color.textSecondary)
                    }
                }
                .onChange(of: selectedItem) { _, newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self) {
                            selectedPhotoData = data
                        }
                    }
                }
                
                // Basics Section
                VStack(spacing: 16) {
                    Text("Details")
                        .font(.title3)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Color.textPrimary)
                    
                    GlassInputContainer("Item Name") {
                        GlassTextField(placeholder: "E.g. Vintage Lamp", text: $name)
                    }
                    
                    GlassInputContainer("Asking Price") {
                        GlassPriceField(value: $askingPrice)
                    }
                    
                    GlassInputContainer("Category") {
                        Picker("Category", selection: $selectedCategory) {
                             Text("Select Category").tag(nil as ItemCategory?)
                             ForEach(categories) { cat in
                                 Text(cat.name).tag(cat as ItemCategory?)
                             }
                        }
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    GlassInputContainer("Description") {
                        TextField("Enter details...", text: $details, axis: .vertical)
                            .lineLimit(3...6)
                            .textFieldStyle(.plain)
                            .foregroundStyle(Color.textPrimary)
                    }
                    
                    if isEditing {
                        GlassInputContainer("Status") {
                            Picker("Status", selection: $status) {
                                ForEach(ItemStatus.allCases) { status in
                                    Text(status.rawValue).tag(status)
                                }
                            }
                            .tint(Color.textPrimary)
                            .labelsHidden()
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                .glassCard()
                
                // Supplier & Commission Section
                VStack(spacing: 16) {
                    Text("Supplier & Commission")
                        .font(.title3)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Color.textPrimary)
                    
                    GlassInputContainer("Location") {
                        Picker("Location", selection: $isInStore) {
                            Text("In Store").tag(true)
                            Text("With Supplier").tag(false)
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    GlassInputContainer("Supplier") {
                        Picker("Supplier", selection: $selectedSupplier) {
                            Text("Select Supplier").tag(nil as Supplier?)
                            ForEach(suppliers) { supplier in
                                Text(supplier.name).tag(supplier as Supplier?)
                            }
                        }
                        .labelsHidden()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    if let _ = selectedCategory {
                        VStack(spacing: 8) {
                            HStack {
                                Text("Commission Rate")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.textSecondary)
                                Spacer()
                                Text(commissionRate.formatted(.percent))
                                    .bold()
                                    .foregroundStyle(Color.textPrimary)
                            }
                            
                            Slider(value: $commissionRate, in: 0...1, step: 0.01)
                                .tint(.blue)
                        }
                        .padding()
                        .background(Color.black.opacity(0.03))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .glassCard()
                
                Spacer(minLength: 40)
            }
            .padding(20)
        }
        .background(Color.white) // Solid background for sheet
        #if os(macOS)
        .frame(minWidth: 500, minHeight: 600)
        #endif
        .navigationTitle(isEditing ? "Edit Item" : "New Item")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    if let item = itemToEdit, item.status == .paid && status != .paid {
                        showingPaidWarning = true
                    } else {
                        save()
                        dismiss()
                    }
                }
                .disabled(name.isEmpty || askingPrice == nil || askingPrice! <= 0)
            }
        }
        .alert("Warning: Edit Paid Item", isPresented: $showingPaidWarning) {
            Button("Cancel", role: .cancel) { }
            Button("Confirm Change", role: .destructive) {
                save()
                dismiss()
            }
        } message: {
            Text("This item is marked as Paid. Changing the status to \(status.rawValue) will remove it from the existing Payout record and may delete the payout if no other items remain. Are you sure?")
        }
        .onAppear {
            if let item = itemToEdit {
                name = item.name
                details = item.details
                selectedCategory = item.category
                askingPrice = item.askingPrice
                commissionRate = item.commissionRate
                selectedSupplier = item.supplier
                selectedPhotoData = item.photoData
                isInStore = item.isInStore
                status = item.status
            } else if selectedCategory == nil, let first = categories.first {
                selectedCategory = first
                commissionRate = first.commissionRate
                askingPrice = nil // Ensure empty for new items
                isInStore = true
                status = .available
            }
        }
        .onChange(of: selectedCategory) { _, newCat in
            if let cat = newCat, itemToEdit == nil {
                commissionRate = cat.commissionRate
            }
        }
    }
    
    private func save() {
        if let item = itemToEdit {
            item.name = name
            item.details = details
            item.category = selectedCategory
            item.askingPrice = askingPrice ?? 0
            item.supplier = selectedSupplier
            item.photoData = selectedPhotoData
            item.isInStore = isInStore
            
            // Handle Paid status change
            if item.status == .paid && status != .paid {
                // Remove from payout
                if let sale = item.sale, let payout = sale.payout {
                    // Update payout amount
                    payout.amount -= sale.payoutAmt
                    
                    // Remove sale relation (SwiftData inverse should handle this but let's be explicit if needed or let it cascade?)
                    // Actually, modifying `payout.sales` or `sale.payout = nil`
                    sale.payout = nil
                    
                    // If payout is empty/zero, delete it?
                    // Re-fetch sales or check if `payout.sales` is empty
                    // Since we just removed one, we should check if any remain
                    if payout.sales?.isEmpty ?? true || payout.amount <= 0 {
                        modelContext.delete(payout)
                    }
                }
            }
            
            item.status = status
        } else {
            let newItem = Item(name: name, details: details, category: selectedCategory, askingPrice: askingPrice ?? 0, supplier: selectedSupplier, isInStore: isInStore)
            newItem.commissionRate = commissionRate
            newItem.photoData = selectedPhotoData
            modelContext.insert(newItem)
        }
    }
}


