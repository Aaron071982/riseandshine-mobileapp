//
//  PreferenceAssessmentView.swift
//  RiseAndShine
//
//  Preference Assessment form
//

import SwiftUI

struct PreferenceAssessmentView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let template: RSAssessmentTemplate
    let sessionId: String?
    
    @State private var items: [String] = []
    @State private var selectedItems: Set<String> = []
    @State private var notes: String = ""
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    var isFormValid: Bool {
        !items.isEmpty && !selectedItems.isEmpty
    }
    
    private var preferenceRanking: [String] {
        // Simple ranking based on selection order (in real app, would track selection order)
        return Array(selectedItems)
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
                            Text("Preference Assessment")
                                .font(.rsLargeTitle)
                                .foregroundColor(.rsTextPrimary)
                            
                            Text(template.subtitle)
                                .font(.rsBody)
                                .foregroundColor(.rsTextSecondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 8)
                        
                        // Items list editor
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Items to Assess")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSItemListEditor(items: $items, placeholder: "Add an item")
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        
                        // Selection area
                        if !items.isEmpty {
                            RSCard {
                                VStack(alignment: .leading, spacing: 16) {
                                    Text("Selected Items")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    Text("Tap items to mark as preferred")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                    
                                    RSChipSelector(options: items, selectedOptions: $selectedItems)
                                }
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            
                            // Preference ranking (if items selected)
                            if !selectedItems.isEmpty {
                                RSCard {
                                    VStack(alignment: .leading, spacing: 16) {
                                        Text("Preference Ranking")
                                            .font(.rsBodyBold)
                                            .foregroundColor(.rsTextPrimary)
                                        
                                        VStack(alignment: .leading, spacing: 8) {
                                            ForEach(Array(preferenceRanking.enumerated()), id: \.element) { index, item in
                                                HStack {
                                                    Text("\(index + 1).")
                                                        .font(.rsBodyBold)
                                                        .foregroundColor(.rsAccent)
                                                        .frame(width: 30)
                                                    
                                                    Text(item)
                                                        .font(.rsBody)
                                                        .foregroundColor(.rsTextPrimary)
                                                    
                                                    Spacer()
                                                }
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, RSLayout.paddingScreen)
                            }
                        }
                        
                        // Notes (optional)
                        RSCard {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Additional Notes (Optional)")
                                    .font(.rsBodyBold)
                                    .foregroundColor(.rsTextPrimary)
                                
                                RSTextArea(placeholder: "Add any additional observations about preferences", text: $notes)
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
            "items": AnyCodable(items),
            "selectedItems": AnyCodable(Array(selectedItems)),
            "preferenceRanking": AnyCodable(preferenceRanking),
            "notes": AnyCodable(notes)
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


