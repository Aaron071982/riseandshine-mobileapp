//
//  RSTopBar.swift
//  RiseAndShine
//
//  Orange top bar with Rise & Shine branding
//

import SwiftUI
#if os(iOS)
import UIKit
#endif

struct RSTopBar: View {
    var body: some View {
        ZStack {
            // Orange gradient background
            LinearGradient(
                colors: [Color.rsAccent, Color.rsAccent.opacity(0.9)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            HStack(spacing: 12) {
                // Logo
                if let logoImage = UIImage(named: "Logo") {
                    Image(uiImage: logoImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                } else {
                    Image(systemName: "sunrise.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }
                
                // Title
                Text("Rise & Shine")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
            }
            .padding(.horizontal, RSLayout.paddingScreen)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
        .frame(height: 80)
    }
}
