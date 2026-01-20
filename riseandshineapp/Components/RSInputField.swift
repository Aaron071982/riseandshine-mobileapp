//
//  RSInputField.swift
//  RiseAndShine
//
//  Custom text input field
//

import SwiftUI

struct RSInputField: View {
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        TextField(placeholder, text: $text)
            .font(.rsBody)
            .foregroundColor(.rsTextPrimary)
            .keyboardType(keyboardType)
            .autocapitalization(.none)
            .autocorrectionDisabled()
            .padding(RSLayout.paddingCard)
            .background(Color.rsBackground)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.rsBorder, lineWidth: 1)
            )
    }
}


