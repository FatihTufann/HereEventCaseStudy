//
//  FormattingConstants.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Formatting tokens shared across value/date renderers.
enum FormattingConstants {
    /// Turkish locale identifier used for wallet and transaction formatting. Value: `"tr_TR"`.
    static let localeTR = "tr_TR"
    /// Standard fractional digit count for monetary values. Value: `2`.
    static let currencyFractionDigits = 2
    /// Fallback text returned when formatting fails. Value: `"-"`.
    static let fallbackText = "-"
}
