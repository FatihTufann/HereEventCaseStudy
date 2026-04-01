//
//  Color+Extensions.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI
import UIKit

/// App-wide semantic color tokens with light/dark variants.
extension Color {
    // MARK: - Brand

    /// Primary brand color token (dynamic).
    static let brandPrimary = Color.dynamic(lightHex: "155EEF", darkHex: "3B82F6")
    /// Secondary light brand color token (dynamic).
    static let brandPrimaryLight = Color.dynamic(lightHex: "2E90FA", darkHex: "60A5FA")
    /// Dark brand accent color token (dynamic).
    static let brandPrimaryDark = Color.dynamic(lightHex: "1849A9", darkHex: "1D4ED8")

    // MARK: - Surfaces

    /// Main page background surface token (dynamic).
    static let surfaceBackground = Color.dynamic(lightHex: "F5F7FA", darkHex: "0B111B")
    /// Secondary surface token for skeletons/contrast blocks (dynamic).
    static let surfaceSecondary = Color.dynamic(lightHex: "EEF2F7", darkHex: "121A27")
    /// Elevated card surface token (dynamic).
    static let surfaceElevated = Color.dynamic(lightHex: "FFFFFF", darkHex: "1B2432")

    // MARK: - Text

    /// Primary text color token (dynamic).
    static let textPrimary = Color.dynamic(lightHex: "101828", darkHex: "F2F4F7")
    /// Secondary text color token (dynamic).
    static let textSecondary = Color.dynamic(lightHex: "475467", darkHex: "98A2B3")
    /// Inverse text token for dark-on-brand usage.
    static let textInverse = Color(hex: "FFFFFF")

    // MARK: - Semantic

    /// Success state color token (dynamic).
    static let semanticSuccess = Color.dynamic(lightHex: "12B76A", darkHex: "32D583")
    /// Warning state color token (dynamic).
    static let semanticWarning = Color.dynamic(lightHex: "F79009", darkHex: "FDB022")
    /// Error state color token (dynamic).
    static let semanticError = Color.dynamic(lightHex: "F04438", darkHex: "F97066")

    // MARK: - UI

    /// Stroke/border color token (dynamic).
    static let stroke = Color.dynamic(lightHex: "D0D5DD", darkHex: "344054")
    /// Divider color token (dynamic).
    static let divider = Color.dynamic(lightHex: "E4E7EC", darkHex: "475467")
    /// Standard shadow color token.
    static let shadowColor = Color.black.opacity(0.14)

    // MARK: - Initializers

    /// Initializes a color from a hex string (`RGB`, `RRGGBB`, `AARRGGBB`).
    init(hex: String, alpha: Double = 1.0) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let red: UInt64
        let green: UInt64
        let blue: UInt64
        let opacity: Double

        switch hex.count {
        case 3:
            red = ((int >> 8) & 0xF) * 17
            green = ((int >> 4) & 0xF) * 17
            blue = (int & 0xF) * 17
            opacity = alpha
        case 6:
            red = (int >> 16) & 0xFF
            green = (int >> 8) & 0xFF
            blue = int & 0xFF
            opacity = alpha
        case 8:
            red = (int >> 16) & 0xFF
            green = (int >> 8) & 0xFF
            blue = int & 0xFF
            opacity = Double((int >> 24) & 0xFF) / 255
        default:
            red = 0
            green = 0
            blue = 0
            opacity = 1
        }

        self.init(
            .sRGB,
            red: Double(red) / 255,
            green: Double(green) / 255,
            blue: Double(blue) / 255,
            opacity: opacity
        )
    }
}

// MARK: - Private Helpers

private extension Color {

    /// Creates a dynamic color by selecting light/dark hex values.
    private static func dynamic(lightHex: String, darkHex: String) -> Color {
        Color(
            UIColor { traitCollection in
                let hex = traitCollection.userInterfaceStyle == .dark ? darkHex : lightHex
                return UIColor(Color(hex: hex))
            }
        )
    }
}
