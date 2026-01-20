//
//  RSSecondaryButton.swift
//  RiseAndShine
//
//  Secondary button component
//

import SwiftUI

struct RSSecondaryButton: View {
    let title: String
    let action: () -> Void
    
    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.rsBodyBold)
                .foregroundColor(.rsAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: RSLayout.cornerRadiusPill)
                        .stroke(Color.rsAccent, lineWidth: 2)
                )
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: false)
    }
}

