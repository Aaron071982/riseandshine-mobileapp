//
//  ToastView.swift
//  RiseAndShine
//
//  Toast notification component
//

import SwiftUI
import Combine

struct ToastView: View {
    let message: String
    let type: ToastType
    
    enum ToastType {
        case success
        case error
        case info
        
        var color: Color {
            switch self {
            case .success:
                return .accentGreen
            case .error:
                return .accentRed
            case .info:
                return .riseOrange
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type == .success ? "checkmark.circle.fill" : type == .error ? "xmark.circle.fill" : "info.circle.fill")
                .foregroundColor(.white)
            Text(message)
                .font(.body)
                .foregroundColor(.white)
            Spacer()
        }
        .padding(16)
        .background(type.color)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
}

struct ToastModifier: ViewModifier {
    @Binding var toast: ToastMessage?
    
    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            
            if let toast = toast {
                VStack {
                    ToastView(message: toast.message, type: toast.type)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .zIndex(1000)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: toast)
            }
        }
    }
}

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let type: ToastView.ToastType
    
    static func == (lhs: ToastMessage, rhs: ToastMessage) -> Bool {
        lhs.id == rhs.id
    }
}

extension View {
    func toast(_ toast: Binding<ToastMessage?>) -> some View {
        modifier(ToastModifier(toast: toast))
    }
}

