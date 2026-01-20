//
//  SplashLogoView.swift
//  RiseAndShine
//
//  Premium logo animation for tutorial intro
//

import SwiftUI

struct SplashLogoView: View {
    let onFinished: () -> Void
    
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.92
    @State private var offset: CGFloat = 0
    @State private var shimmer: Bool = false
    
    var body: some View {
        ZStack {
            // Orange gradient background matching app theme
            LinearGradient(
                colors: [Color.rsAccent, Color.rsAccent.opacity(0.9), Color.rsAccent.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Soft glow background layer
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.15),
                            Color.white.opacity(0.0)
                        ],
                        center: .center,
                        startRadius: 50,
                        endRadius: 200
                    )
                )
                .frame(width: 400, height: 400)
                .blur(radius: 40)
                .opacity(opacity)
            
            // Logo
            VStack(spacing: 16) {
                // Try to load RiseAndShineLogo asset, fallback to system icon
                Group {
                    if let logoImage = UIImage(named: "RiseAndShineLogo") {
                        Image(uiImage: logoImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else {
                        Image(systemName: "sunrise.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 120, height: 120)
                .scaleEffect(scale)
                .opacity(opacity)
                .offset(y: offset)
                .shadow(color: Color.white.opacity(0.3), radius: 20, x: 0, y: 10)
                .overlay(
                    // Shimmer effect
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.clear,
                                    Color.white.opacity(0.3),
                                    Color.clear
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .rotationEffect(.degrees(shimmer ? 90 : -90))
                        .opacity(shimmer ? 1 : 0)
                        .animation(.easeInOut(duration: 0.6).repeatCount(1, autoreverses: false), value: shimmer)
                )
                
                Text("Rise & Shine")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .opacity(opacity)
                    .offset(y: offset * 0.5)
            }
        }
        .onAppear {
            startAnimation()
        }
    }
    
    private func startAnimation() {
        // Phase 1: Fade in + scale to 1.0 (0.4s spring)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            opacity = 1.0
            scale = 1.0
        }
        
        // Phase 2: Hold at full opacity (0.3s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            // Phase 3: Upward drift + shimmer (0.3s)
            withAnimation(.easeOut(duration: 0.3)) {
                offset = -10
                shimmer = true
            }
        }
        
        // Phase 4: Fade out (0.2s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            withAnimation(.easeIn(duration: 0.2)) {
                opacity = 0
            }
        }
        
        // Phase 5: Call onFinished after total duration (1.2s)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            onFinished()
        }
    }
}

#if canImport(UIKit)
import UIKit
#endif


