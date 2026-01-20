//
//  SessionNoteAssessmentView.swift
//  RiseAndShine
//
//  Structured session note assessment form
//

import SwiftUI

struct SessionNoteAssessmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let template: RSAssessmentTemplate
    let sessionId: String?
    
    @State private var whereServicesWere: String = ""
    @State private var whosInvolved: String = ""
    @State private var duration: String = ""
    @State private var endTime: String = ""
    @State private var goalsWorkedOn: String = ""
    @State private var behaviorsObserved: String = ""
    @State private var reinforcersUsed: String = ""
    @State private var generalComments: String = ""
    @State private var summary: String = ""
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.rsBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Session Note")
                                .font(.rsLargeTitle)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text(template.subtitle)
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Where services were
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Where Services Were")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Enter location where services were provided", text: $whereServicesWere)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Who's involved
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Who's Involved")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "List all people involved in the session (staff, family members, etc.)", text: $whosInvolved)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Duration and End
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Duration")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                TextField("Start time", text: $duration)
                                    .font(.rsBody)
                                    .foregroundColor(.rsTextPrimary)
                                    .padding(RSLayout.paddingCard)
                                    .background(Color.rsBackground)
                                    .cornerRadius(RSLayout.cornerRadiusCard)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                            .stroke(Color.rsBorder, lineWidth: 1)
                                    )
                                
                                TextField("End time", text: $endTime)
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
                        
                        // Goals worked on
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Goals Worked On")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Describe the goals targeted during this session", text: $goalsWorkedOn)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Behaviors observed
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Behaviors Observed")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Note any behaviors, both positive and challenging", text: $behaviorsObserved)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Reinforcers used
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Reinforcers Used")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "List reinforcers that were effective during the session", text: $reinforcersUsed)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // General comments
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("General Comments")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Any additional notes or observations", text: $generalComments)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Summary
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Summary")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Write a summary of all information from this session", text: $summary)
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
                    .disabled(isSubmitting)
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
            "whereServicesWere": AnyCodable(whereServicesWere),
            "whosInvolved": AnyCodable(whosInvolved),
            "duration": AnyCodable(duration),
            "endTime": AnyCodable(endTime),
            "goalsWorkedOn": AnyCodable(goalsWorkedOn),
            "behaviorsObserved": AnyCodable(behaviorsObserved),
            "reinforcersUsed": AnyCodable(reinforcersUsed),
            "generalComments": AnyCodable(generalComments),
            "summary": AnyCodable(summary)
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


