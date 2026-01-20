//
//  RiseAndShineApp.swift
//  RiseAndShine
//
//  Main app entry point
//

import SwiftUI

@main
struct RiseAndShineApp: App {
    @StateObject private var appContainer = AppContainer()
    @StateObject private var appState: AppState
    
    init() {
        let container = AppContainer()
        let state = AppState(
            keychainManager: container.keychainManager,
            biometricManager: container.biometricManager
        )
        _appContainer = StateObject(wrappedValue: container)
        _appState = StateObject(wrappedValue: state)
    }
    
    var body: some Scene {
        WindowGroup {
            AppGateView()
                .environmentObject(appContainer)
                .environmentObject(appState)
        }
    }
}

// Scene phase monitoring helper view
struct ScenePhaseMonitor: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Color.clear
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .active {
                    // Re-check session when app becomes active
                    appState.checkSessionIfNeeded()
                }
            }
    }
}

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var appContainer: AppContainer
    @State private var showSplash = true
    
    var body: some View {
        Group {
            switch appState.authStatus {
            case .loggedOut:
                if showSplash {
                    SplashView()
                        .onAppear {
                            // After splash animation, show login
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                showSplash = false
                            }
                        }
                } else {
                    NavigationStack {
                        LoginView()
                    }
                }
            case .otpPending:
                NavigationStack {
                    LoginView()
                }
            case .loggedInNeedsFaceID:
                FaceIDUnlockView()
            case .unlocked:
                MainTabView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.authStatus)
        .sheet(isPresented: $appState.shouldShowEnableFaceID) {
            EnableFaceIDView()
        }
        .onChange(of: appState.authStatus) { oldValue, newStatus in
            // When status changes from loggedOut to something else, reset splash flag
            if newStatus != .loggedOut {
                showSplash = false
            }
        }
    }
}

