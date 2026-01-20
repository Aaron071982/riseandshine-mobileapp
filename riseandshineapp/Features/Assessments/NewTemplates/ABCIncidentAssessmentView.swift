//
//  ABCIncidentAssessmentView.swift
//  RiseAndShine
//
//  ABC Incident Log assessment form
//

import SwiftUI

struct ABCIncidentAssessmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let template: RSAssessmentTemplate
    let sessionId: String?
    
    @State private var behaviorType: Set<String> = []
    @State private var intensity: Int? = nil
    @State private var durationHours: Int = 0
    @State private var durationMinutes: Int = 0
    @State private var antecedent: String = ""
    @State private var behavior: String = ""
    @State private var consequence: String = ""
    @State private var triggerTags: Set<String> = []
    @State private var functionHypothesis: Set<String> = []
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    private let behaviorTypes = ["Aggression", "Self-Injury", "Property Destruction", "Elopement", "Non-compliance", "Other"]
    private let triggerTagsOptions = ["Loud noise", "Transition", "Denied access", "Task demand", "Attention seeking", "Sensory"]
    private let functionOptions = ["Escape/Avoidance", "Attention", "Access to tangibles", "Automatic reinforcement"]
    
    var isFormValid: Bool {
        !behaviorType.isEmpty && intensity != nil && !behavior.isEmpty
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
                            Text("ABC Incident Log")
                                .font(.rsLargeTitle)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text(template.subtitle)
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Behavior type (multi-select)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Behavior Type")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSChipSelector(options: behaviorTypes, selectedOptions: $behaviorType)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Intensity (1-5 rating)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Intensity (1-5)")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSRatingSelector(selectedRating: $intensity)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Duration
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Duration")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSDurationField(hours: $durationHours, minutes: $durationMinutes)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Antecedent
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Antecedent")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "What happened before the behavior?", text: $antecedent)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Behavior description
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Behavior Description")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Describe the behavior in detail", text: $behavior)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Consequence
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Consequence")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "What happened after the behavior?", text: $consequence)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Trigger tags (optional)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Trigger Tags (Optional)")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSChipSelector(options: triggerTagsOptions, selectedOptions: $triggerTags)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Function hypothesis (optional)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Function Hypothesis (Optional)")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSChipSelector(options: functionOptions, selectedOptions: $functionHypothesis, allowMultiple: false)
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
                }
            }
            .rsToast($toast)
        }
    }
    
    private func submitAssessment() {
        isSubmitting = true
        HapticFeedback.success()
        
        let answers: [String: AnyCodable] = [
            "behaviorType": AnyCodable(Array(behaviorType)),
            "intensity": AnyCodable(intensity ?? 0),
            "durationHours": AnyCodable(durationHours),
            "durationMinutes": AnyCodable(durationMinutes),
            "antecedent": AnyCodable(antecedent),
            "behavior": AnyCodable(behavior),
            "consequence": AnyCodable(consequence),
            "triggerTags": AnyCodable(Array(triggerTags)),
            "functionHypothesis": AnyCodable(Array(functionHypothesis))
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


