//
//  SectionHeader.swift
//  RiseAndShine
//
//  Section header component
//

import SwiftUI
import Combine

struct SectionHeader: View {
    let title: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.textPrimary)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
}

