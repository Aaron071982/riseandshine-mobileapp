//
//  OTPInputView.swift
//  RiseAndShine
//
//  6-digit OTP input component
//

import SwiftUI
import Combine

struct OTPInputView: View {
    @Binding var code: String
    @FocusState private var focusedField: Int?
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<6, id: \.self) { index in
                TextField("", text: Binding(
                    get: {
                        index < code.count ? String(code[code.index(code.startIndex, offsetBy: index)]) : ""
                    },
                    set: { newValue in
                        if newValue.count <= 1 {
                            if index < code.count {
                                let startIndex = code.index(code.startIndex, offsetBy: index)
                                code.replaceSubrange(startIndex..<code.index(after: startIndex), with: newValue)
                            } else if index == code.count && newValue.count == 1 {
                                code.append(newValue)
                            }
                            
                            // Auto-advance to next field
                            if newValue.count == 1 && index < 5 {
                                focusedField = index + 1
                            }
                        }
                    }
                ))
                .frame(width: 50, height: 60)
                .font(.title2)
                .multilineTextAlignment(.center)
                #if os(iOS)
                .keyboardType(.numberPad)
                #endif
                .focused($focusedField, equals: index)
                .background(Color.backgroundSecondary)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(focusedField == index ? Color.riseOrange : Color.divider, lineWidth: 2)
                )
            }
        }
        .onAppear {
            focusedField = 0
        }
    }
}

