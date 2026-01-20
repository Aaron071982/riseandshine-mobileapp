//
//  SplashView.swift
//  RiseAndShine
//
//  Splash/launch screen
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

struct SplashView: View {
    @EnvironmentObject var appState: AppState
    @State private var isAnimating = false
    
    var body: some View {
        ZStack {
            Color.backgroundPrimary
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Logo placeholder
                #if os(iOS)
                if let logoImage = UIImage(named: "RiseAndShineLogo") {
                    Image(uiImage: logoImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                } else {
                    // Fallback logo
                    ZStack {
                        Circle()
                            .fill(Color.riseOrange)
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "sunrise.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white)
                    }
                }
                #else
                // Fallback for macOS/other platforms
                ZStack {
                    Circle()
                        .fill(Color.riseOrange)
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: "sunrise.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white)
                }
                #endif
                
                Text("Rise & Shine")
                    .font(.title1)
                    .foregroundColor(.textPrimary)
            }
            .opacity(isAnimating ? 1 : 0)
            .scaleEffect(isAnimating ? 1 : 0.8)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.5)) {
                isAnimating = true
            }
            
            // Check session after brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                appState.checkSession()
            }
        }
    }
}

