//
//  EnableFaceIDView.swift
//  RiseAndShine
//
//  Enable Face ID prompt screen
//

import SwiftUI

struct EnableFaceIDView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var appContainer: AppContainer
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(Color.riseOrange.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: appContainer.biometricManager.biometricType == .faceID ? "faceid" : "touchid")
                    .font(.system(size: 60))
                    .foregroundColor(.riseOrange)
            }
            
            // Content
            VStack(spacing: 16) {
                Text("Enable \(appContainer.biometricManager.biometricType == .faceID ? "Face ID" : "Touch ID")?")
                    .font(.title1)
                    .foregroundColor(.textPrimary)
                
                Text("Use \(appContainer.biometricManager.biometricType == .faceID ? "Face ID" : "Touch ID") to quickly and securely unlock the app")
                    .font(.body)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            
            // Buttons
            VStack(spacing: 16) {
                PrimaryButton(
                    title: "Enable \(appContainer.biometricManager.biometricType == .faceID ? "Face ID" : "Touch ID")",
                    action: {
                        appState.enableBiometrics()
                        dismiss()
                    }
                )
                
                SecondaryButton(
                    title: "Not Now",
                    action: {
                        dismiss()
                    }
                )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Color.backgroundPrimary)
    }
}

