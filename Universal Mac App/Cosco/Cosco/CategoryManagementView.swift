//
//  CategoryManagementView.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
import SwiftData

struct CategoryManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ItemCategory.name) private var categories: [ItemCategory]
    
    @State private var showingAddSheet = false
    @State private var categoryToEdit: ItemCategory?
    @State private var categoryToDelete: ItemCategory?
    @State private var showingDeleteAlert = false
    
    var body: some View {
        List {
            ForEach(categories) { category in
                Button(action: { categoryToEdit = category }) {
                    VStack(alignment: .leading) {
                        Text(category.name)
                            .font(.headline)
                            .foregroundStyle(Color.textPrimary)
                        Text("Commission Rate: \(category.commissionRate.formatted(.percent))")
                            .font(.caption)
                            .foregroundStyle(Color.textSecondary)
                    }
                }
                .swipeActions {
                    Button("Delete", role: .destructive) {
                        categoryToDelete = category
                        showingDeleteAlert = true
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("Categories")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showingAddSheet = true }) {
                    Label("Add Category", systemImage: "plus")
                }
            }

        }
        .toolbarBackground(.hidden)
        .sheet(item: $categoryToEdit) { category in
            NavigationStack {
                CategoryFormView(categoryToEdit: category)
            }
            #if os(macOS)
            .frame(width: 450, height: 450)
            #else
            .presentationDetents([.medium])
            #endif
        }
        .sheet(isPresented: $showingAddSheet) {
            NavigationStack {
                CategoryFormView()
            }
            #if os(macOS)
            .frame(width: 450, height: 450)
            #else
            .presentationDetents([.medium])
            #endif
        }
        .alert("Delete Category?", isPresented: $showingDeleteAlert, presenting: categoryToDelete) { category in
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                delete(category)
            }
        } message: { category in
            Text("Are you sure you want to delete '\(category.name)'? Items in this category will become uncategorized.")
        }
    }
    
    private func delete(_ category: ItemCategory) {
        modelContext.delete(category)
    }
}

struct CategoryFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var existingCategories: [ItemCategory]
    
    var categoryToEdit: ItemCategory?
    
    @State private var name = ""
    @State private var commissionRate: Double = 0.30
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 20) {
                // Name Field
                VStack(alignment: .leading, spacing: 10) {
                    Text("Category Name")
                        .font(.headline)
                        .foregroundStyle(Color.textPrimary)
                    
                    TextField("e.g. Electronics", text: $name)
                        .textFieldStyle(.plain)
                        .padding()
                        .background(Color.black.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black.opacity(0.1), lineWidth: 1)
                        )
                        .foregroundStyle(Color.textPrimary)
                }
                
                Divider().background(Color.black.opacity(0.1))
                
                // Commission Rate Slider
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Commission Rate")
                            .font(.headline)
                            .foregroundStyle(Color.textPrimary)
                        Spacer()
                        Text(commissionRate.formatted(.percent))
                            .font(.body)
                            .bold()
                            .foregroundStyle(.cyan)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.cyan.opacity(0.2))
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(Color.cyan.opacity(0.4), lineWidth: 1)
                            )
                    }
                    
                    Slider(value: $commissionRate, in: 0...1, step: 0.05)
                        .tint(.cyan)
                    
                    Text("This default rate will be applied to new items in this category.")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .glassCard()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .navigationTitle(categoryToEdit == nil ? "New Category" : "Edit Category")
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    save()
                }
                .disabled(name.isEmpty)
            }
        }
        .toolbarBackground(.hidden)
        .alert("Error", isPresented: $showingError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            if let category = categoryToEdit {
                name = category.name
                commissionRate = category.commissionRate
            }
        }
    }
    
    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validation: Unique Name
        if existingCategories.contains(where: {
            $0.name.localizedCaseInsensitiveCompare(trimmedName) == .orderedSame &&
            $0.id != categoryToEdit?.id
        }) {
            errorMessage = "A category with this name already exists."
            showingError = true
            return
        }
        
        if let category = categoryToEdit {
            category.name = trimmedName
            category.commissionRate = commissionRate
        } else {
            let newCategory = ItemCategory(name: trimmedName, commissionRate: commissionRate)
            modelContext.insert(newCategory)
        }
        dismiss()
    }
}
