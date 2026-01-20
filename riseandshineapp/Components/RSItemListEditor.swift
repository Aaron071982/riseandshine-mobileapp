//
//  RSItemListEditor.swift
//  RiseAndShine
//
//  Item list editor for preference assessment
//

import SwiftUI

struct RSItemListEditor: View {
    @Binding var items: [String]
    let placeholder: String
    
    @State private var newItem: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                TextField(placeholder, text: $newItem)
                    .font(.rsBody)
                    .foregroundColor(.rsTextPrimary)
                    .padding(RSLayout.paddingCard)
                    .background(Color.rsCard)
                    .cornerRadius(RSLayout.cornerRadiusCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                            .stroke(Color.rsBorder, lineWidth: 1)
                    )
                
                Button(action: {
                    if !newItem.isEmpty {
                        HapticFeedback.light()
                        items.append(newItem.trimmingCharacters(in: .whitespaces))
                        newItem = ""
                    }
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.rsAccent)
                }
                .disabled(newItem.isEmpty)
            }
            
            if !items.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                        HStack {
                            Text(item)
                                .font(.rsBody)
                                .foregroundColor(.rsTextPrimary)
                            
                            Spacer()
                            
                            Button(action: {
                                HapticFeedback.light()
                                items.remove(at: index)
                            }) {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.rsError)
                            }
                        }
                        .padding(RSLayout.paddingCard)
                        .background(Color.rsBackground)
                        .cornerRadius(RSLayout.cornerRadiusCard)
                    }
                }
            }
        }
    }
}


