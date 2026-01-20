//
//  LoadingOverlay.swift
//  RiseAndShine
//
//  Loading overlay component
//

import SwiftUI
import Combine

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .scaleEffect(1.5)
                .padding(30)
                .background(Color.backgroundPrimary)
                .cornerRadius(16)
        }
    }
}

