//
//  FaceIDUnlockView.swift
//  RiseAndShine
//
//  Face ID unlock screen
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

struct FaceIDUnlockView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var appContainer: AppContainer
    @State private var isAuthenticating = false
    @State private var errorMessage: String?
    @State private var showFallback = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Logo
            #if os(iOS)
            if let logoImage = UIImage(named: "RiseAndShineLogo") {
                Image(uiImage: logoImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
            } else {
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
            
            // Biometric info
            if appContainer.biometricManager.isAvailable {
                VStack(spacing: 12) {
                    Image(systemName: appContainer.biometricManager.biometricType == .faceID ? "faceid" : "touchid")
                        .font(.system(size: 50))
                        .foregroundColor(.riseOrange)
                    
                    Text("Unlock with \(appContainer.biometricManager.biometricType == .faceID ? "Face ID" : "Touch ID")")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.accentYellow)
                    
                    Text("Biometrics unavailable on this device")
                        .font(.headline)
                        .foregroundColor(.textPrimary)
                        .multilineTextAlignment(.center)
                }
            }
            
            Spacer()
            
            // Error message
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.accentRed)
                    .padding(.horizontal, 20)
            }
            
            // Action buttons
            VStack(spacing: 16) {
                if appContainer.biometricManager.isAvailable {
                    PrimaryButton(
                        title: "Unlock",
                        action: {
                            authenticate()
                        },
                        isLoading: isAuthenticating
                    )
                } else {
                    // Fallback for simulator/devices without biometrics
                    PrimaryButton(
                        title: "Unlock (Dev Mode)",
                        action: {
                            appState.unlock()
                        }
                    )
                }
                
                SecondaryButton(
                    title: "Log Out",
                    action: {
                        appState.logout()
                    }
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Color.backgroundPrimary)
        .onAppear {
            // Only auto-authenticate if not already authenticating and not already unlocked
            if appContainer.biometricManager.isAvailable && !isAuthenticating && appState.authStatus == .loggedInNeedsFaceID {
                authenticate()
            }
        }
    }
    private func authenticate() {
        guard !isAuthenticating else { return }
        
        isAuthenticating = true
        errorMessage = nil
        
        Task {
            do {
                let success = try await appContainer.biometricManager.authenticate(
                    reason: "Authenticate to access Rise & Shine"
                )
                
                await MainActor.run {
                    isAuthenticating = false
                    if success {
                        appState.unlock()
                    } else {
                        errorMessage = "Authentication failed"
                    }
                }
            } catch {
                await MainActor.run {
                    isAuthenticating = false
                    let biometricError = error as? BiometricError ?? .unknown
                    
                    switch biometricError {
                    case .userCancel, .systemCancel:
                        // User canceled, don't show error
                        break
                    case .notAvailable:
                        showFallback = true
                        errorMessage = biometricError.localizedDescription
                    default:
                        errorMessage = biometricError.localizedDescription
                    }
                }
            }
        }
    }
}

