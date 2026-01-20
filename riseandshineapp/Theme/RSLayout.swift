//
//  RSLayout.swift
//  RiseAndShine
//
//  Rise & Shine layout constants
//

import SwiftUI

struct RSLayout {
    static let cornerRadiusCard: CGFloat = 22
    static let cornerRadiusPill: CGFloat = 16
    static let paddingScreen: CGFloat = 20
    static let paddingCard: CGFloat = 18
    
    static let shadowColor = Color.black.opacity(0.08)
    static let shadowRadius: CGFloat = 14
    static let shadowY: CGFloat = 6
    
    static func cardShadow() -> some View {
        RoundedRectangle(cornerRadius: cornerRadiusCard)
            .fill(Color.clear)
            .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: shadowY)
    }
}


