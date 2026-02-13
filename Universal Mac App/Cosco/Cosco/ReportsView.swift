//
//  ReportsView.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct ReportsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Item.dateReceived) private var items: [Item]
    @Query(sort: \Sale.saleDate) private var sales: [Sale]
    @Query(sort: \Payout.paymentDate) private var payouts: [Payout]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Reports & Exports")
                    .font(.largeTitle)
                    .bold()
                    .foregroundStyle(Color.textPrimary)
                
                Text("Export your data to CSV format for external analysis or backup.")
                    .foregroundStyle(Color.textSecondary)
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 20)], spacing: 20) {
                    ReportCard(
                        title: "Inventory Report",
                        description: "Export full list of items including current status, pricing, and supplier info.",
                        icon: "cube.box",
                        color: .blue,
                        csvData: generateInventoryCSV(),
                        filename: "inventory_export.csv"
                    )
                    
                    ReportCard(
                        title: "Sales Report",
                        description: "Export sales history with commission and payout breakdowns.",
                        icon: "dollarsign.circle",
                        color: .green,
                        csvData: generateSalesCSV(),
                        filename: "sales_export.csv"
                    )
                    
                    ReportCard(
                        title: "Payouts Report",
                        description: "Export history of payouts made to suppliers.",
                        icon: "creditcard",
                        color: .orange,
                        csvData: generatePayoutsCSV(),
                        filename: "payouts_export.csv"
                    )
                }
                
                Spacer()
            }
            .padding()
        }
        .navigationTitle("Reports")
        .toolbarBackground(.hidden)
    }
    
    // MARK: - CSV Generation
    
    private func generateInventoryCSV() -> String {
        var csv = "ID,Name,Category,Status,Location,Asking Price,Commission Rate,Supplier,Date Received\n"
        
        for item in items {
            let row = [
                item.id.uuidString,
                escapeCSV(item.name),
                escapeCSV(item.category?.name ?? "Uncategorized"),
                item.status.rawValue,
                item.isInStore ? "In Store" : "With Supplier",
                item.askingPrice.formatted(.number.grouping(.never)),
                item.commissionRate.formatted(.number),
                escapeCSV(item.supplier?.name ?? "Unknown"),
                item.dateReceived.formatted(date: .numeric, time: .omitted)
            ].joined(separator: ",")
            csv.append(row + "\n")
        }
        return csv
    }
    
    private func generateSalesCSV() -> String {
        var csv = "Date,Item Name,Sale Price,Commission,Payout Amount,Supplier\n"
        
        for sale in sales {
            let row = [
                sale.saleDate.formatted(date: .numeric, time: .shortened),
                escapeCSV(sale.item?.name ?? "Unknown Item"),
                sale.salePrice.formatted(.number.grouping(.never)),
                sale.commissionAmt.formatted(.number.grouping(.never)),
                sale.payoutAmt.formatted(.number.grouping(.never)),
                escapeCSV(sale.item?.supplier?.name ?? "Unknown")
            ].joined(separator: ",")
            csv.append(row + "\n")
        }
        return csv
    }
    
    private func generatePayoutsCSV() -> String {
        var csv = "Date,Supplier,Amount,Notes\n"
        
        for payout in payouts {
            let row = [
                payout.paymentDate.formatted(date: .numeric, time: .shortened),
                escapeCSV(payout.supplier?.name ?? "Unknown"),
                payout.amount.formatted(.number.grouping(.never)),
                escapeCSV(payout.notes)
            ].joined(separator: ",")
            csv.append(row + "\n")
        }
        return csv
    }
    
    private func escapeCSV(_ text: String) -> String {
        if text.contains(",") || text.contains("\"") || text.contains("\n") {
            let escaped = text.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return text
    }
}

struct ReportCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    let csvData: String
    let filename: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundStyle(color)
                    .padding(10)
                    .background(color.opacity(0.1))
                    .clipShape(Circle())
                
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)
                
                Spacer()
            }
            
            Text(description)
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                
            Spacer()
            
            ShareLink(item: CSVFile(initialText: csvData), preview: SharePreview(filename, image: Image(systemName: "doc.text"))) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Export CSV")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(color.opacity(0.1))
                .foregroundStyle(color)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding()
        .glassCard()
    }
}

// MARK: - CSV Transferable
struct CSVFile: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .commaSeparatedText) { csv in
            SentTransferredFile(try write(csv))
        } importing: { received in
            let data = try Data(contentsOf: received.file)
            return CSVFile(initialText: String(decoding: data, as: UTF8.self))
        }
    }
    
    var text: String
    
    init(initialText: String) {
        text = initialText
    }
    
    static func write(_ csv: CSVFile) throws -> URL {
        let directory = FileManager.default.temporaryDirectory
        let fileName = "export_\(Date().timeIntervalSince1970).csv"
        let url = directory.appendingPathComponent(fileName)
        let bom = "\u{FEFF}"
        try (bom + csv.text).write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
