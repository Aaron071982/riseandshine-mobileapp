//
//  RSPill.swift
//  RiseAndShine
//
//  Status pill component
//

import SwiftUI

enum RSPillStyle {
    case scheduled
    case completed
    case active
    case error
    case custom(Color)
    
    var backgroundColor: Color {
        switch self {
        case .scheduled:
            return .rsAccentSoft
        case .completed:
            return Color.rsSuccess.opacity(0.15)
        case .active:
            return .rsAccentSoft
        case .error:
            return Color.rsError.opacity(0.15)
        case .custom(let color):
            return color.opacity(0.15)
        }
    }
    
    var textColor: Color {
        switch self {
        case .scheduled:
            return .rsAccent
        case .completed:
            return .rsSuccess
        case .active:
            return .rsAccent
        case .error:
            return .rsError
        case .custom(let color):
            return color
        }
    }
}

struct RSPill: View {
    let text: String
    let style: RSPillStyle
    
    init(_ text: String, style: RSPillStyle = .scheduled) {
        self.text = text
        self.style = style
    }
    
    var body: some View {
        Text(text)
            .font(.rsSmallBold)
            .foregroundColor(style.textColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(style.backgroundColor)
            .cornerRadius(RSLayout.cornerRadiusPill)
    }
}

