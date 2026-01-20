//
//  RSIconRow.swift
//  RiseAndShine
//
//  Icon row component for location/contact info
//

import SwiftUI

struct RSIconRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.rsSmall)
                .foregroundColor(.rsTextSecondary)
                .frame(width: 16)
            
            Text(text)
                .font(.rsSmall)
                .foregroundColor(.rsTextSecondary)
        }
    }
}


