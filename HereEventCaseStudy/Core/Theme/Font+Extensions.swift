//
//  Font+Extensions.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

/// Typography tokens used across wallet screens.
extension Font {
    // MARK: - Titles

    /// App-level title font. Value: system 20pt bold.
    static let appTitle = Font.system(size: 20, weight: .bold)
    /// Section title font. Value: system 17pt semibold.
    static let sectionTitle = Font.system(size: 17, weight: .semibold)

    // MARK: - Body

    /// Primary body text font. Value: system 14pt regular.
    static let bodyRegular = Font.system(size: 14, weight: .regular)
    /// Emphasized body text font. Value: system 14pt semibold.
    static let bodyEmphasis = Font.system(size: 14, weight: .semibold)
    /// Secondary/supporting body text font. Value: system 13pt regular.
    static let bodySecondary = Font.system(size: 13, weight: .regular)

    // MARK: - Actions

    /// Primary action label font. Value: system 14pt semibold.
    static let action = Font.system(size: 14, weight: .semibold)
    /// Secondary/small action label font. Value: system 12pt semibold.
    static let actionSmall = Font.system(size: 12, weight: .semibold)

    // MARK: - Finance

    /// Main balance amount font. Value: rounded system 34pt bold.
    static let amountLarge = Font.system(size: 34, weight: .bold, design: .rounded)
}
