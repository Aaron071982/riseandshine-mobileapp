//
//  AppState.swift
//  RiseAndShine
//
//  Global application state
//

import Foundation
import SwiftUI
import Combine

enum AuthStatus {
    case loggedOut
    case otpPending
    case loggedInNeedsFaceID
    case unlocked
}

@MainActor
class AppState: ObservableObject {
    @Published var authStatus: AuthStatus = .loggedOut
    @Published var currentUser: RBTUser?
    @Published var sessionToken: String?
    @Published var isBiometricsEnabled: Bool = false
    @Published var shouldShowEnableFaceID: Bool = false
    @Published var error: AppError?
    @Published var toast: ToastMessage?
    @Published var notificationsEnabled: Bool = false
    
    private let keychainManager: KeychainManager
    let biometricManager: BiometricManager
    
    @AppStorage("notificationsEnabled") private var notificationsEnabledStorage: Bool = false
    
    init(keychainManager: KeychainManager, biometricManager: BiometricManager) {
        self.keychainManager = keychainManager
        self.biometricManager = biometricManager
        loadBiometricsSetting()
        loadNotificationsSetting()
    }
    
    func checkSession() {
        Task {
            do {
                if let token = try keychainManager.getToken() {
                    sessionToken = token
                    // Only set to loggedInNeedsFaceID if we're not already unlocked
                    // This prevents resetting after successful Face ID unlock
                    if authStatus != .unlocked {
                        if isBiometricsEnabled && biometricManager.isAvailable {
                            authStatus = .loggedInNeedsFaceID
                        } else {
                            authStatus = .unlocked
                            await loadUser()
                        }
                    }
                    // If already unlocked, just ensure user is loaded
                    if authStatus == .unlocked {
                        await loadUser()
                    }
                } else {
                    authStatus = .loggedOut
                }
            } catch {
                self.error = AppError.keychainError(error.localizedDescription)
                authStatus = .loggedOut
            }
        }
    }
    
    func checkSessionIfNeeded() {
        // Only re-check if we're in loggedInNeedsFaceID state
        // Don't re-check if already unlocked - prevents infinite Face ID loops
        guard authStatus == .loggedInNeedsFaceID else {
            return
        }
        checkSession()
    }
    
    func setSession(_ session: AuthSession) {
        Task { @MainActor in
            do {
                try keychainManager.saveToken(session.token)
                sessionToken = session.token
                currentUser = session.user
                authStatus = .unlocked
                // Check if we should show Face ID enable screen
                if !isBiometricsEnabled && biometricManager.isAvailable {
                    shouldShowEnableFaceID = true
                }
            } catch {
                self.error = AppError.keychainError(error.localizedDescription)
            }
        }
    }
    
    func logout() {
        Task {
            do {
                try keychainManager.deleteToken()
                sessionToken = nil
                currentUser = nil
                authStatus = .loggedOut
                isBiometricsEnabled = false
                UserDefaults.standard.removeObject(forKey: "isBiometricsEnabled")
            } catch {
                self.error = AppError.keychainError(error.localizedDescription)
            }
        }
    }
    
    func enableBiometrics() {
        isBiometricsEnabled = true
        shouldShowEnableFaceID = false
        UserDefaults.standard.set(true, forKey: "isBiometricsEnabled")
    }
    
    func disableBiometrics() {
        isBiometricsEnabled = false
        UserDefaults.standard.set(false, forKey: "isBiometricsEnabled")
    }
    
    func unlock() {
        authStatus = .unlocked
        Task {
            await loadUser()
        }
    }
    
    private func loadBiometricsSetting() {
        isBiometricsEnabled = UserDefaults.standard.bool(forKey: "isBiometricsEnabled")
    }
    
    private func loadNotificationsSetting() {
        notificationsEnabled = notificationsEnabledStorage
    }
    
    func setNotificationsEnabled(_ enabled: Bool) {
        notificationsEnabled = enabled
        notificationsEnabledStorage = enabled
    }
    
    private func loadUser() async {
        // User is loaded from auth session, but could also fetch here if needed
    }
    
    func showToast(_ message: String, type: ToastView.ToastType) {
        toast = ToastMessage(message: message, type: type)
        
        // Auto-dismiss after 3 seconds
        Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            await MainActor.run {
                toast = nil
            }
        }
    }
}

