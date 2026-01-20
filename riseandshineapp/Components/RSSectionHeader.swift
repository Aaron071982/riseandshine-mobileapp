//
//  RSSectionHeader.swift
//  RiseAndShine
//
//  Section header component
//

import SwiftUI

struct RSSectionHeader: View {
    let title: String
    let subtitle: String?
    
    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.rsSectionHeader)
                .foregroundColor(.rsTextPrimary)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
            }
        }
    }
}


