//
//  RSYesNoToggle.swift
//  RiseAndShine
//
//  Yes/No toggle component with haptics
//

import SwiftUI

struct RSYesNoToggle: View {
    @Binding var selectedChoice: Bool?
    let yesLabel: String
    let noLabel: String
    
    init(selectedChoice: Binding<Bool?>, yesLabel: String = "Yes", noLabel: String = "No") {
        self._selectedChoice = selectedChoice
        self.yesLabel = yesLabel
        self.noLabel = noLabel
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: {
                HapticFeedback.light()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedChoice = true
                }
            }) {
                Text(yesLabel)
                    .font(.rsBodyBold)
                    .foregroundColor(selectedChoice == true ? .white : .rsTextPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(selectedChoice == true ? Color.rsAccent : Color.rsBackground)
                    .cornerRadius(RSLayout.cornerRadiusPill)
            }
            
            Button(action: {
                HapticFeedback.light()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedChoice = false
                }
            }) {
                Text(noLabel)
                    .font(.rsBodyBold)
                    .foregroundColor(selectedChoice == false ? .white : .rsTextPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(selectedChoice == false ? Color.rsAccent : Color.rsBackground)
                    .cornerRadius(RSLayout.cornerRadiusPill)
            }
        }
    }
}


