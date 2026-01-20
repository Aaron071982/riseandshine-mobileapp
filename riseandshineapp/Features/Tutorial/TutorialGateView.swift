//
//  TutorialGateView.swift
//  RiseAndShine
//
//  State machine coordinating splash logo and tutorial video flow
//

import SwiftUI

enum TutorialState {
    case splash
    case video
    case completed
}

struct TutorialGateView: View {
    let onComplete: () -> Void
    
    @State private var currentState: TutorialState = .splash
    
    var body: some View {
        ZStack {
            Group {
                switch currentState {
                case .splash:
                    SplashLogoView {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            currentState = .video
                        }
                    }
                    .transition(.opacity)
                    
                case .video:
                    TutorialVideoView {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            currentState = .completed
                        }
                        // Small delay before calling onComplete to allow animation
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            onComplete()
                        }
                    }
                    .transition(.opacity)
                    
                case .completed:
                    Color.rsBackground
                        .ignoresSafeArea()
                }
            }
        }
        .animation(.easeInOut(duration: 0.4), value: currentState)
    }
}


