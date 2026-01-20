//
//  RSPrimaryButton.swift
//  RiseAndShine
//
//  Primary button component
//

import SwiftUI

struct RSPrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isDisabled: Bool = false
    var isLoading: Bool = false
    
    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        Button(action: {
            HapticFeedback.medium()
            action()
        }) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.rsBodyBold)
                    }
                    Text(title)
                        .font(.rsBodyBold)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(isDisabled ? Color.rsTextSecondary.opacity(0.3) : Color.rsAccent)
            .cornerRadius(RSLayout.cornerRadiusPill)
        }
        .disabled(isDisabled || isLoading)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isDisabled)
    }
}

