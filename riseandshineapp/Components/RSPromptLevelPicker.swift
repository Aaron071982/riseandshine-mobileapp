//
//  RSPromptLevelPicker.swift
//  RiseAndShine
//
//  Prompt level picker for skill acquisition
//

import SwiftUI

enum PromptLevel: String, CaseIterable, Codable {
    case none = "None"
    case verbal = "Verbal"
    case gestural = "Gestural"
    case partial = "Partial"
    case full = "Full"
}

struct RSPromptLevelPicker: View {
    @Binding var selectedLevel: PromptLevel?
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(PromptLevel.allCases, id: \.self) { level in
                Button(action: {
                    HapticFeedback.light()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedLevel = selectedLevel == level ? nil : level
                    }
                }) {
                    HStack {
                        Text(level.rawValue)
                            .font(.rsBody)
                            .foregroundColor(selectedLevel == level ? .white : .rsTextPrimary)
                        
                        Spacer()
                        
                        if selectedLevel == level {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundColor(.white)
                        }
                    }
                    .padding(RSLayout.paddingCard)
                    .background(selectedLevel == level ? Color.rsAccent : Color.rsBackground)
                    .cornerRadius(RSLayout.cornerRadiusCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                            .stroke(selectedLevel == level ? Color.rsAccent : Color.rsBorder, lineWidth: selectedLevel == level ? 2 : 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
}


