//
//  Date+TransactionFormatting.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// Date formatting helpers for transaction list presentation.
extension Date {
    /// Formats the date using the dashboard transaction style in Turkish locale.
    /// - Returns: A short, human-readable date text (for example: `1 Nis 2026`).
    func asTransactionDate() -> String {
        formatted(
            Date.FormatStyle(date: .abbreviated, time: .omitted)
                .locale(Locale(identifier: FormattingConstants.localeTR))
        )
    }
}
