//
//  Models.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import Foundation
import SwiftData

// MARK: - Models

@Model
final class ItemCategory {
    var id: UUID
    var name: String
    var commissionRate: Double
    
    @Relationship(deleteRule: .nullify, inverse: \Item.category)
    var items: [Item]? = []
    
    init(name: String, commissionRate: Double = 0.30) {
        self.id = UUID()
        self.name = name
        self.commissionRate = commissionRate
    }
}

// MARK: - Enums
enum ItemStatus: String, Codable, CaseIterable, Identifiable {
    case available = "Available"
    case sold = "Sold"
    case paid = "Paid"
    case returned = "Returned"
    case reserved = "Reserved"
    
    var id: String { rawValue }
}


@Model
final class Supplier {
    var id: UUID
    var name: String
    var shortName: String
    var contactInfo: String
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade, inverse: \Item.supplier)
    var items: [Item]? = []
    
    @Relationship(deleteRule: .cascade, inverse: \Payout.supplier)
    var payouts: [Payout]? = []
    
    init(name: String, contactInfo: String) {
        self.id = UUID()
        self.name = name
        self.shortName = Supplier.generateShortName(from: name)
        self.contactInfo = contactInfo
        self.createdAt = Date()
    }
    
    static func generateShortName(from name: String) -> String {
        let components = name.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
        
        let abbreviation = components.compactMap { $0.first }
            .prefix(3)
            .map { String($0).uppercased() }
            .joined()
        
        // If name is too short or doesn't have 3 words, fill with remaining Chars if any
        if abbreviation.count < 3 && !name.replacingOccurrences(of: " ", with: "").isEmpty {
           // Fallback to just first 3 chars if no spaces
           let cleaned = name.replacingOccurrences(of: " ", with: "").uppercased()
           return String(cleaned.prefix(3))
        }
        
        return abbreviation
    }
}

@Model
final class Item {
    var id: UUID
    var name: String
    var details: String
    var askingPrice: Decimal
    var commissionRate: Double
    var status: ItemStatus
    var dateReceived: Date
    var isInStore: Bool
    
    @Attribute(.externalStorage)
    var photoData: Data?
    
    @Relationship
    var category: ItemCategory?
    
    @Relationship
    var supplier: Supplier?
    
    @Relationship(deleteRule: .cascade, inverse: \Sale.item)
    var sale: Sale?
    
    init(name: String, details: String, category: ItemCategory?, askingPrice: Decimal, supplier: Supplier?, isInStore: Bool = true) {
        self.id = UUID()
        self.name = name
        self.details = details
        self.category = category
        self.askingPrice = askingPrice
        self.commissionRate = category?.commissionRate ?? 0.30
        self.status = .available
        self.dateReceived = Date()
        self.supplier = supplier
        self.isInStore = isInStore
    }
}

@Model
final class Sale {
    var id: UUID
    var salePrice: Decimal
    var commissionAmt: Decimal
    var payoutAmt: Decimal
    var saleDate: Date
    
    @Relationship
    var item: Item?
    
    @Relationship(inverse: \Payout.sales)
    var payout: Payout?
    
    init(item: Item, salePrice: Decimal) {
        self.id = UUID()
        self.item = item
        self.salePrice = salePrice
        self.saleDate = Date()
        
        // Auto-calc logic
        let rate = Decimal(item.commissionRate)
        let commission = salePrice * rate
        self.commissionAmt = commission
        self.payoutAmt = salePrice - commission
    }
}

@Model
final class Payout {
    var id: UUID
    var amount: Decimal
    var paymentDate: Date
    var notes: String
    
    @Relationship
    var supplier: Supplier?
    
    @Relationship
    var sales: [Sale]? = []
    
    init(supplier: Supplier, amount: Decimal, notes: String, sales: [Sale]) {
        self.id = UUID()
        self.supplier = supplier
        self.amount = amount
        self.paymentDate = Date()
        self.notes = notes
        self.sales = sales
    }
}
