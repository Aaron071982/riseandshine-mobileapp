//
//  TutorialVideoView.swift
//  RiseAndShine
//
//  Full-screen tutorial video player with skip and continue functionality
//

import SwiftUI
import AVKit
import AVFoundation

struct TutorialVideoView: View {
    let onComplete: () -> Void
    
    @State private var player: AVPlayer?
    @State private var playerItem: AVPlayerItem?
    @State private var hasError = false
    @State private var videoEnded = false
    @State private var canContinue = false
    @State private var timeObserver: Any?
    
    var body: some View {
        ZStack {
            // Background
            Color.rsBackground
                .ignoresSafeArea()
            
            if hasError {
                // Error state: friendly message + Continue button
                VStack(spacing: 24) {
                    Image(systemName: "video.slash.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.rsTextSecondary)
                    
                    VStack(spacing: 8) {
                        Text("Video Unavailable")
                            .font(.rsSectionHeader)
                            .foregroundColor(.rsTextPrimary)
                        
                        Text("The tutorial video could not be loaded. You can continue to the app.")
                            .font(.rsBody)
                            .foregroundColor(.rsTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, RSLayout.paddingScreen)
                    }
                    
                    RSPrimaryButton("Continue") {
                        onComplete()
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                    .padding(.top, 20)
                }
                .padding(RSLayout.paddingScreen)
            } else {
                VStack(spacing: 0) {
                    // Top bar with Skip button
                    HStack {
                        Spacer()
                        Button(action: {
                            HapticFeedback.light()
                            skipVideo()
                        }) {
                            Text("Skip")
                                .font(.rsBody)
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.2))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.white.opacity(0.4), lineWidth: 1)
                                        )
                                )
                        }
                        .padding(.trailing, RSLayout.paddingScreen)
                        .padding(.top, 8)
                    }
                    .frame(height: 60)
                    .background(Color.black.opacity(0.3))
                    
                    // Video player area
                    ZStack {
                        if let player = player {
                            VideoPlayer(player: player)
                                .onAppear {
                                    player.play()
                                }
                                .onDisappear {
                                    player.pause()
                                }
                        } else {
                            // Loading state
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(1.5)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // Bottom continue button area
                    VStack(spacing: 12) {
                        if videoEnded {
                            Button(action: {
                                HapticFeedback.medium()
                                replayVideo()
                            }) {
                                HStack {
                                    Image(systemName: "arrow.clockwise")
                                    Text("Replay")
                                }
                                .font(.rsBody)
                                .foregroundColor(.rsTextPrimary)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(Color.rsBorder)
                                )
                            }
                        }
                        
                        RSPrimaryButton("Continue") {
                            HapticFeedback.medium()
                            onComplete()
                        }
                        .disabled(!canContinue)
                        .opacity(canContinue ? 1.0 : 0.6)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.bottom, RSLayout.paddingScreen)
                    }
                    .padding(.top, 20)
                    .background(
                        LinearGradient(
                            colors: [
                                Color.rsBackground.opacity(0.0),
                                Color.rsBackground
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 120)
                    )
                }
            }
        }
        .onAppear {
            loadVideo()
        }
        .onDisappear {
            cleanup()
        }
    }
    
    private func loadVideo() {
        guard let url = Bundle.main.url(forResource: "intro", withExtension: "MOV") else {
            hasError = true
            canContinue = true // Allow continue even on error
            return
        }
        
        let item = AVPlayerItem(url: url)
        playerItem = item
        player = AVPlayer(playerItem: item)
        
        // Observe end of playback using NotificationCenter
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { [weak item] notification in
            guard let notificationItem = notification.object as? AVPlayerItem,
                  notificationItem == item else { return }
            videoEnded = true
            canContinue = true
        }
        
        // Enable continue button after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            canContinue = true
        }
    }
    
    private func skipVideo() {
        player?.pause()
        canContinue = true
        onComplete()
    }
    
    private func replayVideo() {
        videoEnded = false
        player?.seek(to: .zero)
        player?.play()
        
        // Reset continue state
        canContinue = false
        
        // Re-observe end of playback if playerItem exists
        if let item = playerItem {
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak item] notification in
                guard let notificationItem = notification.object as? AVPlayerItem,
                      notificationItem == item else { return }
                videoEnded = true
                canContinue = true
            }
        }
    }
    
    private func cleanup() {
        player?.pause()
        
        // Remove observer for playerItem
        if let item = playerItem {
            NotificationCenter.default.removeObserver(
                self,
                name: .AVPlayerItemDidPlayToEndTime,
                object: item
            )
        }
        
        // Clean up time observer if exists
        if let observer = timeObserver, let player = player {
            player.removeTimeObserver(observer)
        }
        
        playerItem = nil
        player = nil
        timeObserver = nil
    }
}

