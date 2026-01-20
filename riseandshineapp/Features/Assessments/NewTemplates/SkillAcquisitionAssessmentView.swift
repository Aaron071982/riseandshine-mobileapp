//
//  SkillAcquisitionAssessmentView.swift
//  RiseAndShine
//
//  Skill Acquisition Trial Sheet assessment form
//

import SwiftUI

struct SkillAcquisitionAssessmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let template: RSAssessmentTemplate
    let sessionId: String?
    
    @State private var targetName: String = ""
    @State private var numberOfTrials: Int = 5
    @State private var trials: [TrialData] = []
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    var isFormValid: Bool {
        !targetName.isEmpty && !trials.isEmpty && trials.allSatisfy { $0.isCorrect != nil }
    }
    
    private var correctCount: Int {
        trials.filter { $0.isCorrect == true }.count
    }
    
    private var correctPercentage: Int {
        guard !trials.isEmpty else { return 0 }
        return Int((Double(correctCount) / Double(trials.count)) * 100)
    }
    
    private var promptDependency: Bool {
        trials.contains { if let level = $0.promptLevel { return level != PromptLevel.none } else { return false } }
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
                            Text("Skill Acquisition Trial Sheet")
                                .font(.rsLargeTitle)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text(template.subtitle)
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Target name
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Target Name")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                TextField("Enter skill/target name", text: $targetName)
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
                        
                        // Number of trials
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Number of Trials")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                Stepper(value: $numberOfTrials, in: 1...20, onEditingChanged: { _ in
                                    updateTrials()
                                }) {
                                    Text("\(numberOfTrials) trials")
                                        .font(.rsSectionHeader)
                                        .foregroundColor(.rsTextPrimary)
                                }
                                .padding(RSLayout.paddingCard)
                                .background(Color.rsBackground)
                                .cornerRadius(RSLayout.cornerRadiusCard)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Trial grid
                        if !trials.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                RSSectionHeader("Trials")
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                
                                ForEach($trials) { $trial in
                                    RSTrialGridRow(trial: $trial)
                                        .padding(.horizontal, RSLayout.paddingScreen)
                                }
                            }
                            
                            // Summary card
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Summary")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    HStack(spacing: 24) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Correct")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                            
                                            Text("\(correctCount)/\(trials.count)")
                                                .font(.rsSectionHeader)
                                                .foregroundColor(.rsTextPrimary)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Percentage")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                            
                                            Text("\(correctPercentage)%")
                                                .font(.rsSectionHeader)
                                                .foregroundColor(.rsSuccess)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text("Prompt Dependency")
                                                .font(.rsSmall)
                                                .foregroundColor(.rsTextSecondary)
                                            
                                            Text(promptDependency ? "Yes" : "No")
                                                .font(.rsBodyBold)
                                                .foregroundColor(promptDependency ? .rsAccent : .rsTextSecondary)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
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
            .onChange(of: numberOfTrials) { oldValue, newValue in
                updateTrials()
            }
        }
    }
    
    private func updateTrials() {
        if trials.count < numberOfTrials {
            // Add new trials
            for i in trials.count..<numberOfTrials {
                trials.append(TrialData(id: "\(i + 1)", isCorrect: nil, promptLevel: nil))
            }
        } else if trials.count > numberOfTrials {
            // Remove excess trials
            trials = Array(trials.prefix(numberOfTrials))
        }
    }
    
    private func submitAssessment() {
        isSubmitting = true
        HapticFeedback.success()
        
        let trialData = trials.map { trial -> [String: AnyCodable] in
            [
                "isCorrect": AnyCodable(trial.isCorrect ?? false),
                "promptLevel": AnyCodable(trial.promptLevel?.rawValue ?? "")
            ]
        }
        
        let answers: [String: AnyCodable] = [
            "targetName": AnyCodable(targetName),
            "numberOfTrials": AnyCodable(numberOfTrials),
            "trials": AnyCodable(trialData),
            "correctCount": AnyCodable(correctCount),
            "correctPercentage": AnyCodable(correctPercentage),
            "promptDependency": AnyCodable(promptDependency)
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

