# Cosco - Universal Mac App

A comprehensive macOS application for managing sales, inventory, suppliers, and payouts.

## Features

- **Sales Management**: Track and manage sales transactions
- **Inventory Management**: Monitor inventory levels and updates
- **Supplier Management**: Manage supplier information and interactions
- **Payout Management**: Handle payout processing and tracking
- **Reports**: Generate and view business reports
- **Category Management**: Organize products by categories
- **Design System**: Built with a cohesive design system for consistent UI

## Tech Stack

- **Language**: Swift
- **Framework**: SwiftUI
- **Platform**: macOS (Universal Mac App - Intel & Apple Silicon)
- **Project Structure**: Xcode project with unit and UI tests

## Project Structure

```
Cosco/
├── Cosco/                          # Main app target
│   ├── CoscoApp.swift             # App entry point
│   ├── ContentView.swift           # Main content view
│   ├── Models.swift                # Data models
│   ├── DesignSystem.swift          # Design system & styling
│   ├── SalesViews.swift            # Sales-related views
│   ├── InventoryViews.swift        # Inventory-related views
│   ├── SupplierViews.swift         # Supplier-related views
│   ├── PayoutViews.swift           # Payout-related views
│   ├── ReportsView.swift           # Reports view
│   ├── CategoryManagementView.swift # Category management
│   ├── Assets.xcassets/            # Images and icons
│   ├── Cosco.entitlements          # App entitlements
│   └── Info.plist                  # App configuration
├── CoscoTests/                     # Unit tests
└── CoscoUITests/                   # UI tests
```

## Building and Running

### Prerequisites
- macOS 12.0 or later
- Xcode 14.0 or later

### Build Instructions

1. Open the project in Xcode:
   ```bash
   open Cosco.xcodeproj
   ```

2. Select the Cosco scheme and your desired target (Mac)

3. Build and run:
   ```bash
   ⌘B (Build)
   ⌘R (Run)
   ```

## Testing

Run the test suite:
```bash
⌘U (Test in Xcode)
```

Or from command line:
```bash
xcodebuild test -scheme Cosco
```

## Requirements

- macOS 12.0 or later
- Universal app supporting both Intel and Apple Silicon Macs

## Development

The app is organized into functional modules:
- View components for each major feature
- Centralized data models
- Unified design system for consistent styling
- Comprehensive test coverage

## License

[Add your license information here]

## Contact

For inquiries, please contact the development team.
