//
//  AuthViewModel.swift
//  RiseAndShine
//
//  Authentication view model
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var otpCode: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var canResendOTP: Bool = false
    @Published var resendCooldown: Int = 0
    
    var authService: AuthServicing
    var appState: AppState
    private var resendTimer: Timer?
    
    init(authService: AuthServicing, appState: AppState) {
        self.authService = authService
        self.appState = appState
    }
    
    func sendOTP() async {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address"
            return
        }
        
        guard Validators.isValidEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            try await authService.sendOTP(email: email)
            startResendCooldown()
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to send verification code"
        }
        
        isLoading = false
    }
    
    func verifyOTP() async {
        guard otpCode.count == 6 else {
            errorMessage = "Please enter the 6-digit code"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let session = try await authService.verifyOTP(email: email, code: otpCode)
            appState.setSession(session)
            
            // Check if Face ID should be offered - handled by ContentView
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Invalid verification code"
        }
        
        isLoading = false
    }
    
    func resendOTP() async {
        guard canResendOTP else { return }
        
        await sendOTP()
    }
    
    private func startResendCooldown() {
        canResendOTP = false
        resendCooldown = 30
        
        resendTimer?.invalidate()
        
        let weakSelf = self
        let timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            Task { @MainActor [weak weakSelf] in
                guard let self = weakSelf else {
                    timer.invalidate()
                    return
                }
                
                self.resendCooldown -= 1
                
                if self.resendCooldown <= 0 {
                    self.canResendOTP = true
                    timer.invalidate()
                    self.resendTimer = nil
                }
            }
        }
        resendTimer = timer
    }
    
    deinit {
        resendTimer?.invalidate()
    }
}

