//
//  LicenseCard.swift
//  RiseAndShine
//
//  License card component
//

import SwiftUI

struct LicenseCard: View {
    let license: License
    
    private var formattedExpiry: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: license.expiresOn)
    }
    
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(license.name)
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                        
                        Text("License #\(license.licenseNumber)")
                            .font(.bodySmall)
                            .foregroundColor(.textSecondary)
                    }
                    
                    Spacer()
                    
                    if license.isExpired {
                        StatusPill(text: "Expired", color: .accentRed)
                    } else if license.isExpiringSoon {
                        StatusPill(text: "Expiring Soon", color: .accentYellow)
                    } else {
                        StatusPill(text: "Active", color: .accentGreen)
                    }
                }
                
                Divider()
                
                HStack {
                    Text("Expires:")
                        .font(.caption)
                        .foregroundColor(.textSecondary)
                    
                    Text(formattedExpiry)
                        .font(.captionBold)
                        .foregroundColor(.textPrimary)
                }
            }
        }
    }
}

