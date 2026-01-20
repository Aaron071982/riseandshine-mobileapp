//
//  SafetyIncidentAssessmentView.swift
//  RiseAndShine
//
//  Safety / Incident Report assessment form
//

import SwiftUI

struct SafetyIncidentAssessmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let template: RSAssessmentTemplate
    let sessionId: String?
    
    @State private var injuryOccurred: Bool? = nil
    @State private var description: String = ""
    @State private var whoNotified: String = ""
    @State private var followUpRequired: Bool? = nil
    @State private var followUpNotes: String = ""
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    var isFormValid: Bool {
        guard injuryOccurred != nil else { return false }
        if injuryOccurred == true {
            return !description.isEmpty
        }
        if followUpRequired == true {
            return !followUpNotes.isEmpty
        }
        return true
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.rsBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Safety / Incident Report")
                                .font(.rsLargeTitle)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text(template.subtitle)
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Injury occurred (Yes/No)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Did an injury occur?")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSToggleChoice(selectedChoice: $injuryOccurred)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Description (required if yes)
                        if injuryOccurred == true {
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Description (Required)")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSTextArea(placeholder: "Describe the injury and circumstances", text: $description)
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                        
                        // Who was notified
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Who was notified?")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                TextField("e.g., Supervisor, Parent, Administrator", text: $whoNotified)
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextPrimary)
                                    .padding(RSLayout.paddingCard)
                                    .background(Color.rsBackground)
                                    .cornerRadius(RSLayout.cornerRadiusCard)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                            .stroke(Color.rsBorder, lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Follow-up required (Yes/No)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Is follow-up required?")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSToggleChoice(selectedChoice: $followUpRequired)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Follow-up notes (if required)
                        if followUpRequired == true {
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Follow-up Notes (Required)")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSTextArea(placeholder: "Describe required follow-up actions", text: $followUpNotes)
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    .padding(.bottom, 100)
                }
                
                // Sticky submit button
                VStack {
                    Spacer()
                    RSPrimaryButton("Submit Assessment") {
                        submitAssessment()
                    }
                    .disabled(!isFormValid || isSubmitting)
                    .opacity(isFormValid ? 1.0 : 0.6)
                    .padding(.horizontal, RSLayout.paddingScreen)
                    .padding(.bottom, 34)
                    .background(
                        LinearGradient(
                            colors: [Color.rsBackground.opacity(0), Color.rsBackground],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 100)
                    )
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        HapticFeedback.light()
                        dismiss()
                    }
                    .foregroundColor(.rsTextPrimary)
                }
            }
            .rsToast($toast)
            .animation(.easeInOut, value: injuryOccurred)
            .animation(.easeInOut, value: followUpRequired)
        }
    }
    
    private func submitAssessment() {
        isSubmitting = true
        HapticFeedback.success()
        
        let answers: [String: AnyCodable] = [
            "injuryOccurred": AnyCodable(injuryOccurred ?? false),
            "description": AnyCodable(description),
            "whoNotified": AnyCodable(whoNotified),
            "followUpRequired": AnyCodable(followUpRequired ?? false),
            "followUpNotes": AnyCodable(followUpNotes)
        ]
        
        let submission = AssessmentSubmission(
            sessionId: sessionId,
            templateId: template.id,
            answers: answers
        )
        
        Task {
            do {
                try await appContainer.assessmentService.submitAssessment(submission: submission)
                await MainActor.run {
                    isSubmitting = false
                    toast = RSToastMessage(message: "Assessment submitted successfully", type: .success)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        dismiss()
                    }
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    toast = RSToastMessage(message: "Failed to submit assessment", type: .error)
                }
            }
        }
    }
}


