//
//  AssessmentFormView.swift
//  RiseAndShine
//
//  Assessment form with dynamic questions
//

import SwiftUI

struct AssessmentFormView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss
    
    let session: Session
    let template: AssessmentTemplate
    let clientName: String
    
    @State private var answers: [String: AnyCodable] = [:]
    @State private var isSubmitting = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(template.title)
                            .font(.title2)
                            .foregroundColor(.textPrimary)
                        
                        Text(template.description)
                            .font(.body)
                            .foregroundColor(.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    
                    // Questions
                    ForEach(template.questions) { question in
                        QuestionView(
                            question: question,
                            answer: Binding(
                                get: { answers[question.id] },
                                set: { answers[question.id] = $0 }
                            )
                        )
                        .padding(.horizontal, 20)
                    }
                    
                    // Submit button
                    PrimaryButton(
                        title: "Submit Assessment",
                        action: {
                            submitAssessment()
                        },
                        isLoading: isSubmitting,
                        isDisabled: !isFormComplete
                    )
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .background(Color.backgroundSecondary)
            .navigationTitle("Assessment")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                #else
                ToolbarItem(placement: .automatic) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                #endif
            }
        }
    }
    
    private var isFormComplete: Bool {
        template.questions.allSatisfy { question in
            answers[question.id] != nil
        }
    }
    
    private func submitAssessment() {
        isSubmitting = true
        
        Task {
            do {
                let submission = AssessmentSubmission(
                    id: UUID().uuidString,
                    sessionId: session.id,
                    templateId: template.id,
                    answers: answers,
                    submittedAt: Date()
                )
                
                try await appContainer.assessmentService.submitAssessment(submission: submission)
                
                await MainActor.run {
                    isSubmitting = false
                    appState.showToast("Assessment submitted successfully", type: .success)
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isSubmitting = false
                    appState.showToast("Failed to submit assessment", type: .error)
                }
            }
        }
    }
}

struct QuestionView: View {
    let question: AssessmentQuestion
    @Binding var answer: AnyCodable?
    
    var body: some View {
        CardView {
            VStack(alignment: .leading, spacing: 16) {
                Text(question.prompt)
                    .font(.headline)
                    .foregroundColor(.textPrimary)
                
                switch question.type {
                case .rating:
                    RatingQuestionView(answer: $answer)
                case .yesNo:
                    YesNoQuestionView(answer: $answer)
                case .shortText:
                    ShortTextQuestionView(answer: $answer)
                }
            }
        }
    }
}

struct RatingQuestionView: View {
    @Binding var answer: AnyCodable?
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(1...5, id: \.self) { rating in
                Button(action: {
                    answer = AnyCodable(rating)
                }) {
                    Text("\(rating)")
                        .font(.headline)
                        .foregroundColor(answer?.value as? Int == rating ? .white : .textPrimary)
                        .frame(width: 50, height: 50)
                        .background(answer?.value as? Int == rating ? Color.riseOrange : Color.backgroundSecondary)
                        .cornerRadius(12)
                }
            }
        }
    }
}

struct YesNoQuestionView: View {
    @Binding var answer: AnyCodable?
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: {
                answer = AnyCodable(true)
            }) {
                Text("Yes")
                    .font(.headline)
                    .foregroundColor(answer?.value as? Bool == true ? .white : .textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(answer?.value as? Bool == true ? Color.riseOrange : Color.backgroundSecondary)
                    .cornerRadius(12)
            }
            
            Button(action: {
                answer = AnyCodable(false)
            }) {
                Text("No")
                    .font(.headline)
                    .foregroundColor(answer?.value as? Bool == false ? .white : .textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(answer?.value as? Bool == false ? Color.riseOrange : Color.backgroundSecondary)
                    .cornerRadius(12)
            }
        }
    }
}

struct ShortTextQuestionView: View {
    @Binding var answer: AnyCodable?
    @State private var text: String = ""
    
    var body: some View {
        TextField("Enter your response", text: $text, axis: .vertical)
            .textFieldStyle(.plain)
            .padding(12)
            .background(Color.backgroundSecondary)
            .cornerRadius(8)
            .lineLimit(3...6)
            .onChange(of: text) { oldValue, newValue in
                answer = AnyCodable(newValue)
            }
            .onAppear {
                if let stringValue = answer?.value as? String {
                    text = stringValue
                }
            }
    }
}

