//
//  SessionProgressAssessmentView.swift
//  RiseAndShine
//
//  Session Progress Assessment form
//

import SwiftUI

struct SessionProgressAssessmentView: View {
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
    
    @State private var engagementRating: Int? = nil
    @State private var metObjectives: Bool? = nil
    @State private var observations: String = ""
    @State private var qualityRating: Int? = nil
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    var isFormValid: Bool {
        engagementRating != nil && metObjectives != nil && qualityRating != nil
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
                            Text("Session Progress Assessment")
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
                            // Engagement rating
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("How engaged was the client during the session?")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSRatingSelector(selectedRating: $engagementRating)
                                }
                            }
                            
                            // Met objectives
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Did the client meet the session objectives?")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSToggleChoice(selectedChoice: $metObjectives)
                                }
                            }
                            
                            // Observations
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Any notable behaviors or observations?")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSTextArea(placeholder: "Enter observations...", text: $observations)
                                }
                            }
                            
                            // Quality rating
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Rate the overall session quality")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    RSRatingSelector(selectedRating: $qualityRating)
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
            "engagementRating": AnyCodable(engagementRating ?? 0),
            "metObjectives": AnyCodable(metObjectives ?? false),
            "observations": AnyCodable(observations),
            "qualityRating": AnyCodable(qualityRating ?? 0)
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
