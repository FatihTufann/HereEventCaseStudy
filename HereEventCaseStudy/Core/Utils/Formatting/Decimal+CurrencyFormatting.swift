//
//  Decimal+CurrencyFormatting.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Currency formatting helpers for `Decimal` values used across wallet screens.
extension Decimal {
    /// Formats the decimal as a localized currency string (for example: `₺1.250,75`).
    /// - Parameter code: ISO 4217 currency code (for example: `TRY`).
    /// - Returns: Localized currency text with configured fraction digits.
    func asCurrency(code: String) -> String {
        formatted(
            .currency(code: code)
                .locale(Locale(identifier: FormattingConstants.localeTR))
                .precision(.fractionLength(FormattingConstants.currencyFractionDigits))
        )
    }

    /// Formats the decimal as a signed localized currency string (for example: `+₺25,00`, `-₺45,00`).
    /// - Parameter code: ISO 4217 currency code (for example: `TRY`).
    /// - Returns: Signed currency text where positive values are prefixed with `+` and negatives with `-`.
    func asSignedCurrency(code: String) -> String {
        let formatted = abs(self).asCurrency(code: code)
        return self >= 0 ? "+\(formatted)" : "-\(formatted)"
    }
}
