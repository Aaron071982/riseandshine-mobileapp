//
//  RSDurationField.swift
//  RiseAndShine
//
//  Duration input field (hours/minutes)
//

import SwiftUI

struct RSDurationField: View {
    @Binding var hours: Int
    @Binding var minutes: Int
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Hours")
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
                
                Stepper(value: $hours, in: 0...23) {
                    Text("\(hours)")
                        .font(.rsSectionHeader)
                        .foregroundColor(.rsTextPrimary)
                        .frame(width: 50)
                }
                .padding(RSLayout.paddingCard)
                .background(Color.rsBackground)
                .cornerRadius(RSLayout.cornerRadiusCard)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Minutes")
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
                
                Stepper(value: $minutes, in: 0...59, step: 15) {
                    Text("\(minutes)")
                        .font(.rsSectionHeader)
                        .foregroundColor(.rsTextPrimary)
                        .frame(width: 50)
                }
                .padding(RSLayout.paddingCard)
                .background(Color.rsBackground)
                .cornerRadius(RSLayout.cornerRadiusCard)
            }
        }
    }
}


