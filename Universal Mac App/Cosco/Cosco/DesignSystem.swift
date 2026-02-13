//
//  DesignSystem.swift
//  Cosco
//
//  Created by Antigravity on 25/01/26.
//

import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

// MARK: - Colors
extension Color {
    // Soft, elegant gradients for light mode
    static let liquidBackground1 = Color(red: 0.85, green: 0.90, blue: 1.0).opacity(0.6) // Soft Blue
    static let liquidBackground2 = Color(red: 0.95, green: 0.85, blue: 0.95).opacity(0.6) // Soft Purple/Pink
    static let accentGlass = Color.black.opacity(0.05)
    static let textPrimary = Color.black
    static let textSecondary = Color.black.opacity(0.6)
}

// MARK: - View Modifiers

struct LiquidGlassBackground: View {
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea() // Pure white background
            // Blobs removed for pure white look
        }
    }
}

struct BlobView: View {
    let color: Color
    let position: UnitPoint
    
    var body: some View {
        EmptyView() // Disabled blobs
    }
}

struct GlassCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color(red: 241/255, green: 241/255, blue: 241/255)) // Light grey #F1F1F1
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.black.opacity(0.05), lineWidth: 1) // Subtle border
            )
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5) // Soft shadow
    }
}

extension View {
    func glassCard() -> some View {
        modifier(GlassCardModifier())
    }
    
    func liquidGlassBackground() -> some View {
        ZStack {
            LiquidGlassBackground()
            self
        }
    }
}

// MARK: - Cross-Platform Image Helpers

struct PlatformImageView: View {
    let data: Data
    
    var body: some View {
        #if os(macOS)
        if let nsImage = NSImage(data: data) {
            Image(nsImage: nsImage)
                .resizable()
        }
        #else
        if let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
        }
        #endif
    }
}

// MARK: - Glass Form Components

struct GlassInputContainer<Content: View>: View {
    let label: String
    let content: Content
    
    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
                .padding(.leading, 4)
            
            content
                .padding()
                .background(Color.white) // White input background for contrast on grey cards
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.black.opacity(0.1), lineWidth: 1)
                )
        }
    }
}

struct GlassTextField: View {
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        TextField(placeholder, text: $text)
            .textFieldStyle(.plain)
            .foregroundStyle(Color.textPrimary)
            #if os(macOS)
            .toggleStyle(.switch)
            #endif
    }
}

struct GlassPriceField: View {
    @Binding var value: Decimal?
    
    var body: some View {
        HStack(spacing: 2) {
            Text("$")
                .foregroundStyle(Color.textSecondary)
            TextField("0.00", value: $value, format: .number.precision(.fractionLength(2)))
                .textFieldStyle(.plain)
                .foregroundStyle(Color.textPrimary)
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
        }
    }
}

