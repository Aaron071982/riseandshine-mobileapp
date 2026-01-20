//
//  SignatureCaptureView.swift
//  RiseAndShine
//
//  Guardian signature capture sheet for clock out
//

import SwiftUI

struct SignatureCaptureView: View {
    let session: Session
    let clientName: String
    let onSave: (SignaturePayload) -> Void
    let onGuardianUnavailable: (GuardianUnavailablePayload) -> Void
    let onCancel: () -> Void
    
    @State private var signatureImage: UIImage?
    @State private var strokeCount: Int = 0
    @State private var guardianName: String = ""
    @State private var showGuardianUnavailable = false
    @State private var missingReason: String = ""
    @State private var missingNote: String = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    // Reason options
    private let missingReasons = [
        "Guardian not present at session",
        "Emergency situation",
        "Guardian unavailable - will follow up",
        "Other"
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Session summary card
                    RSCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Session Summary")
                                .font(.rsSectionHeader)
                                .foregroundColor(.rsTextPrimary)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                InfoRow(icon: "person.fill", label: "Client", value: clientName)
                                InfoRow(icon: "calendar", label: "Date", value: formattedDate)
                                InfoRow(icon: "clock.fill", label: "Time", value: "\(formatTime(session.startTime)) - \(formatTime(session.endTime))")
                                InfoRow(icon: "mappin.circle.fill", label: "Location", value: session.locationName)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                    .padding(.top, 20)
                    
                    if !showGuardianUnavailable {
                        // Signature capture section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Guardian Signature")
                                    .font(.rsSectionHeader)
                                    .foregroundColor(.rsTextPrimary)
                                Spacer()
                                Button(action: {
                                    HapticFeedback.light()
                                    clearSignature()
                                }) {
                                    Text("Clear")
                                        .font(.rsBody)
                                        .foregroundColor(.rsAccent)
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            SignaturePadView(
                                signatureImage: $signatureImage,
                                strokeCount: $strokeCount
                            )
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            // Guardian name field (optional)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Guardian Name (Optional)")
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextSecondary)
                                
                                TextField("Enter guardian name", text: $guardianName)
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextPrimary)
                                    .padding(RSLayout.paddingCard)
                                    .background(Color.rsCard)
                                    .cornerRadius(RSLayout.cornerRadiusCard)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                            .stroke(Color.rsBorder, lineWidth: 1)
                                    )
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            // Guardian not available option
                            Button(action: {
                                HapticFeedback.light()
                                withAnimation {
                                    showGuardianUnavailable = true
                                }
                            }) {
                                HStack {
                                    Image(systemName: "exclamationmark.circle")
                                    Text("Guardian Not Available")
                                }
                                .font(.rsBody)
                                .foregroundColor(.rsError)
                                .padding(.horizontal, RSLayout.paddingScreen)
                            }
                        }
                        .padding(.top, 8)
                    } else {
                        // Guardian unavailable flow
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Guardian Unavailable")
                                .font(.rsSectionHeader)
                                .foregroundColor(.rsTextPrimary)
                                .padding(.horizontal, RSLayout.paddingScreen)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Reason")
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextSecondary)
                                
                                Picker("Reason", selection: $missingReason) {
                                    Text("Select a reason").tag("")
                                    ForEach(missingReasons, id: \.self) { reason in
                                        Text(reason).tag(reason)
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding(RSLayout.paddingCard)
                                .background(Color.rsCard)
                                .cornerRadius(RSLayout.cornerRadiusCard)
                                .overlay(
                                    RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                        .stroke(Color.rsBorder, lineWidth: 1)
                                )
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Additional Notes (Required)")
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextSecondary)
                                
                                RSTextArea(placeholder: "Enter details about why guardian is unavailable...", text: $missingNote)
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            Button(action: {
                                HapticFeedback.light()
                                withAnimation {
                                    showGuardianUnavailable = false
                                }
                            }) {
                                Text("Back to Signature")
                                    .font(.rsBody)
                                    .foregroundColor(.rsAccent)
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                        }
                        .padding(.top, 8)
                    }
                }
                .padding(.bottom, 100) // Space for sticky button
            }
            .background(Color.rsBackground)
            .safeAreaInset(edge: .bottom) {
                // Sticky action buttons
                VStack(spacing: 12) {
                    if showGuardianUnavailable {
                        RSPrimaryButton("Save & Clock Out") {
                            saveGuardianUnavailable()
                        }
                        .disabled(missingReason.isEmpty || missingNote.isEmpty)
                        .padding(.horizontal, RSLayout.paddingScreen)
                    } else {
                        RSPrimaryButton("Save Signature & Clock Out") {
                            saveSignature()
                        }
                        .disabled(!isValidSignature)
                        .padding(.horizontal, RSLayout.paddingScreen)
                    }
                }
                .padding(.vertical, RSLayout.paddingScreen)
                .background(
                    LinearGradient(
                        colors: [
                            Color.rsBackground.opacity(0.0),
                            Color.rsBackground
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 120)
                    .blur(radius: 10)
                )
            }
            .navigationTitle("Guardian Signature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        HapticFeedback.light()
                        onCancel()
                    }
                    .foregroundColor(.rsTextSecondary)
                }
            }
            .alert("Validation Error", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var isValidSignature: Bool {
        // Require at least 3 strokes or a valid image
        return strokeCount >= 3 || signatureImage != nil
    }
    
    private var formattedDate: String {
        guard let date = session.dateValue else { return session.date }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    private func formatTime(_ timeString: String) -> String {
        // Convert HH:mm to 12-hour format
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        
        return timeString
    }
    
    private func clearSignature() {
        // Clear signature by creating a new SignaturePadView state
        signatureImage = nil
        strokeCount = 0
    }
    
    private func saveSignature() {
        guard isValidSignature else {
            errorMessage = "Please provide a signature with at least 3 strokes."
            showError = true
            return
        }
        
        guard let image = signatureImage,
              let imageData = image.pngData() else {
            errorMessage = "Could not export signature. Please try again."
            showError = true
            return
        }
        
        let payload = SignaturePayload(
            sessionId: session.id,
            imageData: imageData,
            signerName: guardianName.isEmpty ? nil : guardianName,
            signedAt: Date()
        )
        
        HapticFeedback.success()
        onSave(payload)
    }
    
    private func saveGuardianUnavailable() {
        guard !missingReason.isEmpty else {
            errorMessage = "Please select a reason."
            showError = true
            return
        }
        
        guard !missingNote.isEmpty else {
            errorMessage = "Please provide additional notes."
            showError = true
            return
        }
        
        let payload = GuardianUnavailablePayload(
            sessionId: session.id,
            reason: missingReason,
            note: missingNote,
            recordedAt: Date()
        )
        
        HapticFeedback.success()
        onGuardianUnavailable(payload)
    }
}

// Helper view for info rows
struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.rsAccent)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
                
                Text(value)
                    .font(.rsBody)
                    .foregroundColor(.rsTextPrimary)
            }
            
            Spacer()
        }
    }
}

#if os(iOS)
import UIKit
#endif

