//
//  RSTextArea.swift
//  RiseAndShine
//
//  Custom text area component
//

import SwiftUI

struct RSTextArea: View {
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(.rsBody)
                    .foregroundColor(.rsTextSecondary)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 8)
            }
            
            TextEditor(text: $text)
                .font(.rsBody)
                .foregroundColor(.rsTextPrimary)
                .scrollContentBackground(.hidden)
                .padding(4)
        }
        .frame(minHeight: 100)
        .padding(RSLayout.paddingCard - 4)
        .background(Color.rsBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.rsBorder, lineWidth: 1)
        )
    }
}


