//
//  RSSessionHeaderCard.swift
//  RiseAndShine
//
//  Session header card component
//

import SwiftUI

struct RSSessionHeaderCard: View {
    let clientName: String
    let timeRange: String
    let location: String
    
    var body: some View {
        RSCard {
            VStack(alignment: .leading, spacing: 12) {
                Text(clientName)
                    .font(.rsBodyBold)
                    .foregroundColor(.rsTextPrimary)
                
                Text(timeRange)
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
                
                RSIconRow(icon: "mappin.circle.fill", text: location)
            }
        }
    }
}


