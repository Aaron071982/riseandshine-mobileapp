//
//  RSTrialGridRow.swift
//  RiseAndShine
//
//  Trial grid row for skill acquisition
//

import SwiftUI

struct TrialData: Identifiable {
    let id: String
    var isCorrect: Bool?
    var promptLevel: PromptLevel?
}

struct RSTrialGridRow: View {
    @Binding var trial: TrialData
    
    var body: some View {
        HStack(spacing: 12) {
            // Trial number
            Text("Trial \(trial.id)")
                .font(.rsSmallBold)
                .foregroundColor(.rsTextSecondary)
                .frame(width: 70, alignment: .leading)
            
            // Correct/Incorrect toggle
            HStack(spacing: 8) {
                Button(action: {
                    HapticFeedback.light()
                    trial.isCorrect = true
                }) {
                    Text("✓")
                        .font(.rsBodyBold)
                        .foregroundColor(trial.isCorrect == true ? .white : .rsSuccess)
                        .frame(width: 40, height: 40)
                        .background(trial.isCorrect == true ? Color.rsSuccess : Color.rsSuccess.opacity(0.15))
                        .cornerRadius(8)
                }
                
                Button(action: {
                    HapticFeedback.light()
                    trial.isCorrect = false
                }) {
                    Text("✗")
                        .font(.rsBodyBold)
                        .foregroundColor(trial.isCorrect == false ? .white : .rsError)
                        .frame(width: 40, height: 40)
                        .background(trial.isCorrect == false ? Color.rsError : Color.rsError.opacity(0.15))
                        .cornerRadius(8)
                }
            }
            
            Spacer()
            
            // Prompt level picker (compact)
            Menu {
                ForEach(PromptLevel.allCases, id: \.self) { level in
                    Button(level.rawValue) {
                        HapticFeedback.light()
                        trial.promptLevel = level
                    }
                }
                
                Button("Clear") {
                    trial.promptLevel = nil
                }
            } label: {
                HStack {
                    Text(trial.promptLevel?.rawValue ?? "Prompt")
                        .font(.rsSmall)
                        .foregroundColor(.rsTextPrimary)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(.rsTextSecondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.rsBackground)
                .cornerRadius(8)
            }
        }
        .padding(RSLayout.paddingCard)
        .background(Color.rsCard)
        .cornerRadius(RSLayout.cornerRadiusCard)
    }
}


