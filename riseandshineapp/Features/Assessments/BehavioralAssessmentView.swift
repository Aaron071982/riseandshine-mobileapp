//
//  BehavioralAssessmentView.swift
//  RiseAndShine
//
//  Behavioral Assessment form
//

import SwiftUI

struct BehavioralAssessmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let template: RSAssessmentTemplate
    let sessionId: String?
    
    // Legacy support - if RSSession provided, extract sessionId
    init(template: RSAssessmentTemplate, sessionId: String?) {
        self.template = template
        self.sessionId = sessionId
    }
    
    init(session: RSSession, template: RSAssessmentTemplate) {
        self.template = template
        self.sessionId = session.id
    }
    
    @State private var challengingBehaviors: Bool? = nil
    @State private var interventionEffectiveness: Int? = nil
    @State private var interventionStrategies: String = ""
    @State private var clientResponse: Int? = nil
    @State private var additionalNotes: String = ""
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    var isFormValid: Bool {
        challengingBehaviors != nil && interventionEffectiveness != nil && clientResponse != nil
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
                            Text("Behavioral Assessment")
                                .font(.rsLargeTitle)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text(template.subtitle)
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Form cards
                        VStack(spacing: 16) {
                            // Challenging behaviors
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Were there any challenging behaviors?")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSToggleChoice(selectedChoice: $challengingBehaviors)
                                }
                            }
                            
                            // Intervention effectiveness
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("How effective were the interventions?")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSRatingSelector(selectedRating: $interventionEffectiveness)
                                }
                            }
                            
                            // Intervention strategies
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Describe the intervention strategies used")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSTextArea(placeholder: "Describe strategies...", text: $interventionStrategies)
                                }
                            }
                            
                            // Client response
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Client's response to interventions")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSRatingSelector(selectedRating: $clientResponse)
                                }
                            }
                            
                            // Additional notes
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Additional notes or recommendations")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSTextArea(placeholder: "Enter additional notes...", text: $additionalNotes)
                                }
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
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
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.rsCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: RSLayout.cornerRadiusPill)
                            .stroke(Color.rsBorder, lineWidth: 1)
                    )
                }
            }
            .rsToast($toast)
        }
    }
    
    private func submitAssessment() {
        isSubmitting = true
        HapticFeedback.success()
        
        let answers: [String: AnyCodable] = [
            "challengingBehaviors": AnyCodable(challengingBehaviors ?? false),
            "interventionEffectiveness": AnyCodable(interventionEffectiveness ?? 0),
            "interventionStrategies": AnyCodable(interventionStrategies),
            "clientResponse": AnyCodable(clientResponse ?? 0),
            "additionalNotes": AnyCodable(additionalNotes)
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
