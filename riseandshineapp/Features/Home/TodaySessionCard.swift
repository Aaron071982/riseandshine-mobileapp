//
//  TodaySessionCard.swift
//  RiseAndShine
//
//  Today's session card component
//

import SwiftUI

struct TodaySessionCard: View {
    let session: Session
    let clientName: String
    
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(clientName)
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                        
                        Text("\(session.startTime) - \(session.endTime)")
                            .font(.bodySmall)
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    StatusPill(
                        text: session.status.rawValue.capitalized,
                        color: session.status == .completed ? .accentGreen : .riseOrange
                    )
                }
                
                HStack(spacing: 8) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundColor(.textTertiary)
                        .font(.caption)
                    
                    Text(session.locationName)
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                }
            }
        }
    }
}

