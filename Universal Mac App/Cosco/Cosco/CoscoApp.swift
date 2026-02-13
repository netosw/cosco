//
//  CoscoApp.swift
//  Cosco
//
//  Created by Ernesto Rojo on 25/01/26.
//

import SwiftUI
import SwiftData

@main
struct CoscoApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Supplier.self,
            Item.self,
            ItemCategory.self,
            Sale.self,
            Payout.self
        ])
        // CloudKit syncing is enabled by the presence of the iCloud entitlement and this configuration.
        // SwiftData automatically handles syncing to the iCloud container specified in the entitlements.
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
