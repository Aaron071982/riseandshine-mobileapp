//
//  RSToast.swift
//  RiseAndShine
//
//  Toast notification component
//

import SwiftUI

enum RSToastType {
    case success
    case error
    case info
    
    var color: Color {
        switch self {
        case .success:
            return .rsSuccess
        case .error:
            return .rsError
        case .info:
            return .rsAccent
        }
    }
    
    var icon: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"
        case .error:
            return "xmark.circle.fill"
        case .info:
            return "info.circle.fill"
        }
    }
}

struct RSToast: View {
    let message: String
    let type: RSToastType
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .foregroundColor(.white)
                .font(.rsBody)
            
            Text(message)
                .font(.rsBody)
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding(RSLayout.paddingCard)
        .background(type.color)
        .cornerRadius(RSLayout.cornerRadiusPill)
        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
        .padding(.horizontal, RSLayout.paddingScreen)
    }
}

struct RSToastModifier: ViewModifier {
    @Binding var toast: RSToastMessage?
    
    func body(content: Content) -> some View {
        ZStack(alignment: .top) {
            content
            
            if let toast = toast {
                VStack {
                    RSToast(message: toast.message, type: toast.type)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .zIndex(1000)
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: toast)
            }
        }
    }
}

struct RSToastMessage: Identifiable, Equatable {
    let id = UUID()
    let message: String
    let type: RSToastType
    
    static func == (lhs: RSToastMessage, rhs: RSToastMessage) -> Bool {
        lhs.id == rhs.id
    }
}

extension View {
    func rsToast(_ toast: Binding<RSToastMessage?>) -> some View {
        modifier(RSToastModifier(toast: toast))
    }
}


