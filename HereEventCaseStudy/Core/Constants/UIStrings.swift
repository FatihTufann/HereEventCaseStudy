//
//  UIStrings.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import Foundation

/// User-facing static strings grouped by feature context.
enum UIStrings {
    /// Strings used by the Wallet Dashboard flow.
    enum Dashboard {
        /// Navigation title on the dashboard screen. Value: `"Digital Wallet"`.
        static let title = "Digital Wallet"
        /// Section title for linked children cards. Value: `"Linked Children"`.
        static let linkedChildren = "Linked Children"
        /// Section title for recent transactions. Value: `"Recent Transactions"`.
        static let recentTransactions = "Recent Transactions"
        /// CTA text used to open the full transactions list. Value: `"See All"`.
        static let seeAll = "See All"
        /// Label above the wallet balance amount. Value: `"Current Balance"`.
        static let currentBalance = "Current Balance"
        /// Primary action text on the balance card. Value: `"Top Up"`.
        static let topUp = "Top Up"
        /// Loading state subtitle while dashboard data is fetched. Value: `"Loading wallet..."`.
        static let loadingWallet = "Loading wallet..."
        /// Empty-state title shown when there is no transaction history. Value: `"No transactions yet"`.
        static let noTransactionsTitle = "No transactions yet"
        /// Empty-state body text shown for brand new wallets. Value: `"Once spending starts, your recent transaction list will appear here."`.
        static let noTransactionsMessage = "Once spending starts, your recent transaction list will appear here."
        /// Error-state title shown when dashboard fetch fails. Value: `"Could not load wallet"`.
        static let loadErrorTitle = "Could not load wallet"
        /// Retry button title in error state. Value: `"Retry"`.
        static let retry = "Retry"
    }

    /// Strings used by the bottom tab bar and placeholder tabs.
    enum MainTab {
        /// Wallet tab title. Value: `"Wallet"`.
        static let wallet = "Wallet"
        /// Activity tab title. Value: `"Activity"`.
        static let activity = "Activity"
        /// Profile tab title. Value: `"Profile"`.
        static let profile = "Profile"

        /// Placeholder subtitle for the Activity tab in this case study. Value: `"Activity tab is intentionally non-functional in this case study."`.
        static let activitySubtitle = "Activity tab is intentionally non-functional in this case study."
        /// Placeholder subtitle for the Profile tab in this case study. Value: `"Profile tab is intentionally non-functional in this case study."`.
        static let profileSubtitle = "Profile tab is intentionally non-functional in this case study."
    }
}
