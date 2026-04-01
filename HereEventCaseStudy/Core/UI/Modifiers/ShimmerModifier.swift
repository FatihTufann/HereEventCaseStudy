//
//  ShimmerModifier.swift
//  HereEventCaseStudy
//
//  Created by Fatih Tufan on 31.03.2026.
//

import SwiftUI

struct ShimmerModifier: ViewModifier {
    let isAnimating: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var phase: CGFloat = -1

    func body(content: Content) -> some View {
        content
            .overlay {
                if isAnimating && !reduceMotion {
                    GeometryReader { geometry in
                        LinearGradient(
                            colors: [.clear, highlightColor, .clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .frame(width: max(geometry.size.width, 1) * 1.6)
                        .offset(x: phase * max(geometry.size.width, 1) * 2)
                    }
                    .mask(content)
                }
            }
            .onAppear {
                startAnimationIfNeeded()
            }
            .onChange(of: isAnimating) { _, _ in
                startAnimationIfNeeded()
            }
            .onChange(of: reduceMotion) { _, _ in
                startAnimationIfNeeded()
            }
    }

    private var highlightColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.18) : Color.white.opacity(0.5)
    }

    private func startAnimationIfNeeded() {
        phase = -1
        guard isAnimating, !reduceMotion else { return }
        withAnimation(.linear(duration: 1.25).repeatForever(autoreverses: false)) {
            phase = 1
        }
    }
}

extension View {
    func shimmer(isAnimating: Bool = true) -> some View {
        modifier(ShimmerModifier(isAnimating: isAnimating))
    }
}
