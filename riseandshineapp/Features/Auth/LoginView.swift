//
//  LoginView.swift
//  RiseAndShine
//
//  Login screen with email input
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

struct LoginView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: AuthViewModel
    @State private var showOTP = false
    @FocusState private var isEmailFocused: Bool
    
    init() {
        let tempState = AppState(keychainManager: KeychainManager(), biometricManager: BiometricManager())
        _viewModel = StateObject(wrappedValue: AuthViewModel(authService: MockAuthService(), appState: tempState))
    }
    
    var body: some View {
        ZStack {
            // Orange gradient background
            LinearGradient(
                colors: [Color.riseOrange, Color.riseOrange.opacity(0.8)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 80)
                
                // Logo and branding at top
                VStack(spacing: 12) {
                    logoView
                    
                    Text("Rise & Shine")
                        .font(.system(size: 32, weight: .bold, design: .default))
                        .foregroundColor(.white)
                    
                    Text("ABA Portal")
                        .font(.system(size: 16, weight: .regular, design: .default))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.bottom, 40)
                
                Spacer()
                
                // White card with login form
                VStack(spacing: 0) {
                    VStack(spacing: 24) {
                        // Header
                        Text("Sign in to continue")
                            .font(.system(size: 20, weight: .semibold, design: .default))
                            .foregroundColor(.textPrimary)
                            .padding(.top, 32)
                        
                        // Email input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.system(size: 14, weight: .medium, design: .default))
                                .foregroundColor(.textPrimary)
                            
                            TextField("Enter your email", text: $viewModel.email)
                                .textFieldStyle(.plain)
                                #if os(iOS)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                                #endif
                                .focused($isEmailFocused)
                                .font(.system(size: 16, weight: .regular, design: .default))
                                .foregroundColor(.textPrimary)
                                .padding(16)
                                .background(Color.backgroundSecondary)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(isEmailFocused ? Color.riseOrange : Color.divider, lineWidth: 1.5)
                                )
                            
                            if let error = viewModel.errorMessage {
                                Text(error)
                                    .font(.system(size: 12, weight: .regular, design: .default))
                                    .foregroundColor(.accentRed)
                                    .padding(.top, 4)
                            }
                        }
                        
                        // Send code button
                        Button(action: {
                            Task {
                                await viewModel.sendOTP()
                                if viewModel.errorMessage == nil {
                                    showOTP = true
                                }
                            }
                        }) {
                            HStack {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Send Verification Code")
                                        .font(.system(size: 16, weight: .semibold, design: .default))
                                        .foregroundColor(.white)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(viewModel.isLoading ? Color.riseOrange.opacity(0.7) : Color.riseOrange)
                            .cornerRadius(12)
                            .shadow(color: Color.riseOrange.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(viewModel.isLoading)
                        .padding(.top, 8)
                        
                        // Footer text
                        VStack(spacing: 8) {
                            Text("Sign in with your email and password")
                                .font(.system(size: 12, weight: .regular, design: .default))
                                .foregroundColor(.textSecondary)
                            
                            Text("Contact admin to create an account")
                                .font(.system(size: 12, weight: .regular, design: .default))
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 32)
                    }
                    .padding(.horizontal, 24)
                }
                .background(Color.white)
                .cornerRadius(24, corners: [.topLeft, .topRight])
                .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: -5)
            }
        }
        .onAppear {
            viewModel.authService = appContainer.authService
            viewModel.appState = appState
        }
        .navigationDestination(isPresented: $showOTP) {
            OTPView(email: viewModel.email)
        }
    }
    
    @ViewBuilder
    private var logoView: some View {
        #if os(iOS)
        if let logoImage = UIImage(named: "AppIcon") {
            Image(uiImage: logoImage)
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .clipShape(Circle())
        } else if let logoImage = UIImage(named: "RiseAndShineLogo") {
            Image(uiImage: logoImage)
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .clipShape(Circle())
        } else {
            fallbackLogo
        }
        #else
        fallbackLogo
        #endif
    }
    
    private var fallbackLogo: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 100, height: 100)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
            
            Text("R&S")
                .font(.system(size: 36, weight: .bold, design: .default))
                .foregroundColor(.riseOrange)
        }
    }
}

// Extension for rounded corners on specific corners
extension View {
    func cornerRadius(_ radius: CGFloat, corners: [RectCorner]) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: Set(corners)))
    }
}

enum RectCorner: Hashable, Sendable {
    case topLeft
    case topRight
    case bottomLeft
    case bottomRight
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: Set<RectCorner> = [.topLeft, .topRight, .bottomLeft, .bottomRight]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let topLeft = CGPoint(x: rect.minX, y: rect.minY)
        let topRight = CGPoint(x: rect.maxX, y: rect.minY)
        let bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
        let bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)
        
        let topLeftRadius: CGFloat = corners.contains(.topLeft) ? radius : 0
        let topRightRadius: CGFloat = corners.contains(.topRight) ? radius : 0
        let bottomRightRadius: CGFloat = corners.contains(.bottomRight) ? radius : 0
        let bottomLeftRadius: CGFloat = corners.contains(.bottomLeft) ? radius : 0
        
        path.move(to: CGPoint(x: topLeft.x + topLeftRadius, y: topLeft.y))
        path.addLine(to: CGPoint(x: topRight.x - topRightRadius, y: topRight.y))
        if topRightRadius > 0 {
            path.addQuadCurve(to: CGPoint(x: topRight.x, y: topRight.y + topRightRadius), control: topRight)
        }
        path.addLine(to: CGPoint(x: bottomRight.x, y: bottomRight.y - bottomRightRadius))
        if bottomRightRadius > 0 {
            path.addQuadCurve(to: CGPoint(x: bottomRight.x - bottomRightRadius, y: bottomRight.y), control: bottomRight)
        }
        path.addLine(to: CGPoint(x: bottomLeft.x + bottomLeftRadius, y: bottomLeft.y))
        if bottomLeftRadius > 0 {
            path.addQuadCurve(to: CGPoint(x: bottomLeft.x, y: bottomLeft.y - bottomLeftRadius), control: bottomLeft)
        }
        path.addLine(to: CGPoint(x: topLeft.x, y: topLeft.y + topLeftRadius))
        if topLeftRadius > 0 {
            path.addQuadCurve(to: CGPoint(x: topLeft.x + topLeftRadius, y: topLeft.y), control: topLeft)
        }
        path.closeSubpath()
        
        return path
    }
}
