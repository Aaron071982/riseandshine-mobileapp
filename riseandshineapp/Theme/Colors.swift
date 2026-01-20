//
//  Colors.swift
//  RiseAndShine
//
//  Rise & Shine brand colors
//

import SwiftUI

extension Color {
    // Primary brand color - Rise & Shine Orange
    static let riseOrange = Color(red: 1.0, green: 0.42, blue: 0.21) // #FF6B35
    
    // Background colors
    static let backgroundPrimary = Color.white
    static let backgroundSecondary = Color(red: 0.98, green: 0.98, blue: 0.98)
    
    // Text colors
    static let textPrimary = Color(red: 0.13, green: 0.13, blue: 0.13)
    static let textSecondary = Color(red: 0.45, green: 0.45, blue: 0.45)
    static let textTertiary = Color(red: 0.65, green: 0.65, blue: 0.65)
    
    // Accent colors
    static let accentGreen = Color(red: 0.2, green: 0.7, blue: 0.3)
    static let accentRed = Color(red: 0.9, green: 0.2, blue: 0.2)
    static let accentYellow = Color(red: 1.0, green: 0.75, blue: 0.0)
    
    // Divider
    static let divider = Color(red: 0.9, green: 0.9, blue: 0.9)
    
    // Card shadow
    static let cardShadow = Color.black.opacity(0.08)
}

