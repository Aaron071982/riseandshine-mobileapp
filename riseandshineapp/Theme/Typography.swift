//
//  Typography.swift
//  RiseAndShine
//
//  Typography system for Rise & Shine
//

import SwiftUI

extension Font {
    // Title styles
    static let title1 = Font.system(size: 28, weight: .bold, design: .default)
    static let title2 = Font.system(size: 22, weight: .semibold, design: .default)
    static let title3 = Font.system(size: 20, weight: .semibold, design: .default)
    
    // Headline styles
    static let headline = Font.system(size: 17, weight: .semibold, design: .default)
    static let headline2 = Font.system(size: 16, weight: .semibold, design: .default)
    
    // Body styles
    static let body = Font.system(size: 17, weight: .regular, design: .default)
    static let bodyBold = Font.system(size: 17, weight: .semibold, design: .default)
    static let bodySmall = Font.system(size: 15, weight: .regular, design: .default)
    
    // Caption styles
    static let caption = Font.system(size: 13, weight: .regular, design: .default)
    static let captionBold = Font.system(size: 13, weight: .semibold, design: .default)
    static let captionSmall = Font.system(size: 11, weight: .regular, design: .default)
}

