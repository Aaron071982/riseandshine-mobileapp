//
//  AppGateView.swift
//  RiseAndShine
//
//  Root gate that checks tutorial completion before showing main app
//

import SwiftUI

struct AppGateView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @AppStorage("didCompleteTutorial") private var didCompleteTutorial = false
    
    var body: some View {
        Group {
            if didCompleteTutorial {
                ContentView()
                    .environmentObject(appContainer)
                    .environmentObject(appState)
                    .toast($appState.toast)
                    .onAppear {
                        appState.checkSession()
                    }
                    .background(ScenePhaseMonitor())
            } else {
                TutorialGateView(onComplete: {
                    didCompleteTutorial = true
                })
            }
        }
        .animation(.easeInOut(duration: 0.3), value: didCompleteTutorial)
    }
}


