# Cosco

A modern macOS application for managing consignment inventory, sales, and supplier payouts. Built with SwiftUI and SwiftData for a seamless native experience.

## Features

- **Inventory Management**: Track items from suppliers with detailed information, categories, and status updates
- **Supplier Management**: Manage supplier information, contact details, and track their inventory and payouts
- **Sales Tracking**: Record sales transactions with automatic commission calculations based on category rates
- **Payout Processing**: Calculate and manage supplier payouts with flexible commission structures
- **Category Management**: Define product categories with custom commission rates
- **Reporting**: Generate sales reports and inventory analytics
- **iCloud Sync**: Automatic syncing across devices with CloudKit integration

## Technical Stack

- **Language**: Swift
- **UI Framework**: SwiftUI
- **Database**: SwiftData with CloudKit sync
- **Platform**: macOS (Universal App - Apple Silicon & Intel)
- **Target**: macOS 14.0+

## Project Structure

```
Cosco/
├── CoscoApp.swift                 # App entry point and data model setup
├── ContentView.swift              # Main navigation and dashboard
├── Models.swift                   # Core data models (Supplier, Item, Sale, Payout)
├── InventoryViews.swift          # Inventory management UI
├── SupplierViews.swift           # Supplier management UI
├── SalesViews.swift              # Sales tracking UI
├── PayoutViews.swift             # Payout processing UI
├── ReportsView.swift             # Analytics and reporting
├── CategoryManagementView.swift  # Category configuration
├── DesignSystem.swift            # Shared UI components and styling
├── Cosco.entitlements            # iCloud and app capabilities
└── Assets.xcassets               # App icons and images
```

## Data Models

### Supplier
Represents a supplier with contact information and relationships to items and payouts.

### Item
Products from suppliers with category, pricing, status tracking, and optional photos.

### ItemCategory
Product categories with configurable commission rates (default 30%).

### Sale
Transaction records linking items to sales prices with automatic commission calculations.

### Payout
Supplier payment records aggregating sales and commission amounts.

## Key Features Explained

### Commission Calculation
- Each category has a configurable commission rate
- When an item sells, commission is calculated as: `commission = salePrice × commissionRate`
- Payout amount for supplier: `payoutAmount = salePrice - commission`

### Item Status Tracking
Items can have the following statuses:
- **Available**: Item is in inventory and ready for sale
- **Reserved**: Item is held for a specific buyer
- **Sold**: Item has been sold
- **Paid**: Supplier has been paid for the item
- **Returned**: Item was returned to the supplier

### iCloud Sync
The app uses CloudKit for automatic synchronization across devices. Data is stored in the iCloud container specified in the app entitlements.

## Getting Started

### Requirements
- Xcode 15.0 or later
- macOS 14.0 or later (for development)
- Apple Developer account (for iCloud features)

### Building

1. Clone the repository:
```bash
git clone https://github.com/netosw/cosco.git
cd cosco
```

2. Open the project in Xcode:
```bash
open Cosco.xcodeproj
```

3. Build and run:
   - Select the Cosco scheme
   - Choose a Mac destination
   - Press Cmd+R to build and run

### Configuration

To enable iCloud sync:
1. Open `Cosco.entitlements`
2. Ensure your Apple Developer Team ID is configured in Xcode
3. Build and run on a Mac with iCloud enabled

## Usage

### Managing Suppliers
1. Navigate to the Suppliers section
2. Add new suppliers with contact information
3. Track all items consigned from each supplier

### Adding Items
1. Go to Inventory
2. Create new items with:
   - Name and description
   - Category (to determine commission rate)
   - Asking price
   - Associated supplier
3. Items are automatically marked as "Available"

### Recording Sales
1. Find the sold item in Inventory
2. Update status to "Sold"
3. Enter the actual sale price
4. Commission is calculated automatically

### Processing Payouts
1. Navigate to Payouts
2. Create new payouts for suppliers
3. Select associated sales
4. Review calculated amounts and notes

## Development

### Adding New Features

The project uses MVVM architecture with SwiftUI:
- Models define data structures
- Views handle UI presentation
- App container manages data persistence

### Testing

Tests are included in the `CoscoTests` and `CoscoUITests` targets for unit and UI testing.

## App Capabilities

- ✅ Consignment inventory tracking
- ✅ Multi-supplier support
- ✅ Flexible commission rates
- ✅ Sales recording and tracking
- ✅ Payout management
- ✅ Photo storage for items
- ✅ iCloud synchronization
- ✅ macOS native interface

## Contributing

This is an active project. Feel free to submit issues and enhancement requests!

## Author

Created by Ernesto Rojo

## License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Note**: This is a native macOS app designed specifically for consignment shop management. For the best experience, run on macOS 14.0 or later.
