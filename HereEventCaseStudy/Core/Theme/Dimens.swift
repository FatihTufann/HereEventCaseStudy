//
//  Dimens.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import CoreGraphics

/// Shared spacing and size tokens for consistent layout.
enum Dimens {
    /// Spacing scale used for paddings and stack gaps.
    enum Spacing {
        /// Extra-extra-small spacing. Value: 2.
        static let xxs: CGFloat = 2
        /// Extra-small spacing. Value: 4.
        static let xs: CGFloat = 4
        /// Small spacing. Value: 8.
        static let sm: CGFloat = 8
        /// Compact spacing. Value: 10.
        static let compact: CGFloat = 10
        /// Medium spacing. Value: 12.
        static let md: CGFloat = 12
        /// Large spacing. Value: 16.
        static let lg: CGFloat = 16
        /// Extra-large spacing. Value: 20.
        static let xl: CGFloat = 20
        /// Extra-extra-large spacing. Value: 24.
        static let xxl: CGFloat = 24
    }

    /// Standard insets for screen and card containers.
    enum Insets {
        /// Root screen horizontal/outer inset. Value: 16.
        static let screen: CGFloat = 16
        /// Card content inset. Value: 12.
        static let card: CGFloat = 12
        /// Vertical section separation inset. Value: 24.
        static let section: CGFloat = 24
        /// Balance card content inset. Value: 20.
        static let balanceCard: CGFloat = 20
    }

    /// Corner radius tokens for rounded surfaces.
    enum Radius {
        /// Default card radius. Value: 12.
        static let card: CGFloat = 12
        /// Child card radius. Value: 14.
        static let childCard: CGFloat = 14
        /// Section container radius. Value: 16.
        static let section: CGFloat = 16
        /// Balance card radius. Value: 18.
        static let balanceCard: CGFloat = 18
    }

    /// Icon size tokens.
    enum Icon {
        /// Avatar circle size. Value: 38.
        static let avatar: CGFloat = 38
        /// Transaction icon glyph size. Value: 20.
        static let transaction: CGFloat = 20
        /// Transaction icon frame size. Value: 28.
        static let transactionFrame: CGFloat = 28
        /// Generic state icon size. Value: 40.
        static let state: CGFloat = 40
        /// Error-state icon size. Value: 42.
        static let error: CGFloat = 42
    }

    /// Fixed control/surface sizes.
    enum Size {
        /// Width of horizontal child card. Value: 180.
        static let childCardWidth: CGFloat = 180
        /// Vertical padding for "See All" button row. Value: 10.
        static let seeAllVerticalPadding: CGFloat = 10
    }

    /// Shadow style tokens.
    enum Shadow {
        /// Shadow blur radius. Value: 12.
        static let radius: CGFloat = 12
        /// Shadow vertical offset. Value: 6.
        static let yOffset: CGFloat = 6
    }
}
