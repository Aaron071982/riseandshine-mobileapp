//
//  OTPView.swift
//  RiseAndShine
//
//  OTP verification screen
//

import SwiftUI

struct OTPView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: AuthViewModel
    let email: String
    
    init(email: String) {
        self.email = email
        let tempState = AppState(keychainManager: KeychainManager(), biometricManager: BiometricManager())
        _viewModel = StateObject(wrappedValue: AuthViewModel(authService: MockAuthService(), appState: tempState))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer()
                    .frame(height: 40)
                
                // Header
                VStack(spacing: 12) {
                    Text("Enter Verification Code")
                        .font(.title1)
                        .foregroundColor(.textPrimary)
                    
                    Text("We sent a code to")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                    
                    Text(email)
                        .font(.bodyBold)
                        .foregroundColor(.textPrimary)
                }
                
                // OTP input
                OTPInputView(code: $viewModel.otpCode)
                    .padding(.horizontal, 20)
                
                // Error message
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.accentRed)
                        .padding(.horizontal, 20)
                }
                
                // Verify button
                PrimaryButton(
                    title: "Verify",
                    action: {
                        Task {
                            await viewModel.verifyOTP()
                        }
                    },
                    isLoading: viewModel.isLoading,
                    isDisabled: viewModel.otpCode.count != 6
                )
                .padding(.horizontal, 20)
                
                // Resend code
                VStack(spacing: 8) {
                    if viewModel.canResendOTP {
                        Button(action: {
                            Task {
                                await viewModel.resendOTP()
                            }
                        }) {
                            Text("Resend Code")
                                .font(.body)
                                .foregroundColor(.riseOrange)
                        }
                    } else {
                        Text("Resend code in \(viewModel.resendCooldown)s")
                            .font(.caption)
                            .foregroundColor(.textTertiary)
                    }
                }
                .padding(.top, 8)
                
                Spacer()
            }
        }
        .background(Color.backgroundPrimary)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            viewModel.authService = appContainer.authService
            viewModel.appState = appState
            viewModel.email = email
        }
    }
}

