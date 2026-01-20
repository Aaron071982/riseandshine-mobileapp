//
//  AssessmentFlowView.swift
//  RiseAndShine
//
//  Primary assessment flow: Treatment Plans -> Session Notes
//

import SwiftUI

enum AssessmentFlowStep {
    case treatmentPlans
    case sessionNotes
}

struct AssessmentFlowView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let session: Session
    let clientName: String
    
    @State private var currentStep: AssessmentFlowStep = .treatmentPlans
    @State private var treatmentPlans: [RSTreatmentPlan] = []
    @State private var targetTrials: [String: RSTargetTrials] = [:] // targetId -> trials
    @State private var isLoading = false
    @State private var toast: RSToastMessage?
    @State private var isSubmitting = false
    
    // Session Notes state
    @State private var whereServicesWere: String = ""
    @State private var whosInvolved: String = ""
    @State private var duration: String = ""
    @State private var endTime: String = ""
    @State private var goalsWorkedOn: String = ""
    @State private var behaviorsObserved: String = ""
    @State private var reinforcersUsed: String = ""
    @State private var generalComments: String = ""
    @State private var summary: String = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.rsBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Progress indicator
                    ProgressIndicator(currentStep: currentStep)
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .padding(.top, 16)
                    
                    // Content
                    ScrollView {
                        VStack(spacing: 24) {
                            if currentStep == .treatmentPlans {
                                TreatmentPlansStepView(
                                    treatmentPlans: treatmentPlans,
                                    targetTrials: $targetTrials,
                                    isLoading: isLoading
                                )
                            } else {
                                SessionNotesStepView(
                                    session: session,
                                    whereServicesWere: $whereServicesWere,
                                    whosInvolved: $whosInvolved,
                                    duration: $duration,
                                    endTime: $endTime,
                                    goalsWorkedOn: $goalsWorkedOn,
                                    behaviorsObserved: $behaviorsObserved,
                                    reinforcersUsed: $reinforcersUsed,
                                    generalComments: $generalComments,
                                    summary: $summary
                                )
                            }
                        }
                        .padding(.bottom, 100)
                    }
                    
                    // Navigation buttons
                    VStack(spacing: 12) {
                        if currentStep == .treatmentPlans {
                            RSPrimaryButton("Continue to Session Notes") {
                                HapticFeedback.medium()
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    currentStep = .sessionNotes
                                }
                            }
                            .disabled(!canProceedFromTreatmentPlans)
                            .opacity(canProceedFromTreatmentPlans ? 1.0 : 0.6)
                        } else {
                            HStack(spacing: 12) {
                                Button(action: {
                                    HapticFeedback.light()
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        currentStep = .treatmentPlans
                                    }
                                }) {
                                    Text("Back")
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 16)
                                        .background(Color.rsCard)
                                        .cornerRadius(RSLayout.cornerRadiusCard)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                                                .stroke(Color.rsBorder, lineWidth: 1)
                                        )
                                }
                                
                                RSPrimaryButton("Submit Assessment") {
                                    submitAssessment()
                                }
                                .disabled(!canSubmit || isSubmitting)
                                .opacity(canSubmit ? 1.0 : 0.6)
                            }
                        }
                    }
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
            .task {
                await loadTreatmentPlans()
            }
            .onAppear {
                // Autofill session notes from session data
                autofillSessionNotes()
            }
        }
    }
    
    private var canProceedFromTreatmentPlans: Bool {
        // Allow proceeding if at least one plan has trials filled, or allow "No trials" option
        !targetTrials.isEmpty && targetTrials.values.contains { !$0.results.isEmpty }
    }
    
    private var canSubmit: Bool {
        !summary.isEmpty && !endTime.isEmpty
    }
    
    private func loadTreatmentPlans() async {
        isLoading = true
        do {
            let plans = try await appContainer.treatmentPlanService.fetchTreatmentPlans(sessionId: session.id)
            await MainActor.run {
                treatmentPlans = plans
                // Initialize target trials
                for plan in plans {
                    for target in plan.targets {
                        if targetTrials[target.id] == nil {
                            targetTrials[target.id] = RSTargetTrials(
                                id: UUID().uuidString,
                                targetId: target.id,
                                results: Array(repeating: .na, count: target.trialCount)
                            )
                        }
                    }
                }
                isLoading = false
            }
        } catch {
            await MainActor.run {
                isLoading = false
                toast = RSToastMessage(message: "Failed to load treatment plans", type: .error)
            }
        }
    }
    
    private func autofillSessionNotes() {
        // Autofill from session data
        whereServicesWere = session.locationName.isEmpty ? "Home" : session.locationName
        whosInvolved = "Parent/Caregiver, RBT"
        
        // Format times
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "h:mm a"
        
        if let startDate = timeFormatter.date(from: session.startTime) {
            duration = displayFormatter.string(from: startDate)
        } else {
            duration = session.startTime
        }
        
        if let endDate = timeFormatter.date(from: session.endTime) {
            endTime = displayFormatter.string(from: endDate)
        } else {
            endTime = session.endTime
        }
    }
    
    private func submitAssessment() {
        isSubmitting = true
        HapticFeedback.success()
        
        // Build submission
        let trialsArray = Array(targetTrials.values)
        let sessionNotes = RSSessionNotesSubmission(
            whereServicesWere: whereServicesWere,
            whosInvolved: whosInvolved,
            duration: duration,
            endTime: endTime,
            goalsWorkedOn: goalsWorkedOn,
            behaviorsObserved: behaviorsObserved,
            reinforcersUsed: reinforcersUsed,
            generalComments: generalComments,
            summary: summary
        )
        
        let submission = RSClinicalSubmission(
            sessionId: session.id,
            treatmentPlanTrials: trialsArray,
            sessionNotes: sessionNotes,
            submittedAt: Date()
        )
        
        Task {
            do {
                try await appContainer.clinicalDocumentationService.submitClinical(submission: submission)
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

// MARK: - Progress Indicator

struct ProgressIndicator: View {
    let currentStep: AssessmentFlowStep
    
    var body: some View {
        HStack(spacing: 12) {
            // Step 1
            HStack(spacing: 8) {
                Circle()
                    .fill(currentStep == .treatmentPlans ? Color.rsAccent : Color.rsTextSecondary.opacity(0.3))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Text("1")
                            .font(.rsSmallBold)
                            .foregroundColor(currentStep == .treatmentPlans ? .white : .rsTextSecondary)
                    )
                
                Text("Treatment Plans")
                    .font(.rsSmallBold)
                    .foregroundColor(currentStep == .treatmentPlans ? .rsAccent : .rsTextSecondary)
            }
            
            // Connector
            Rectangle()
                .fill(currentStep == .sessionNotes ? Color.rsAccent : Color.rsTextSecondary.opacity(0.3))
                .frame(height: 2)
            
            // Step 2
            HStack(spacing: 8) {
                Circle()
                    .fill(currentStep == .sessionNotes ? Color.rsAccent : Color.rsTextSecondary.opacity(0.3))
                    .frame(width: 24, height: 24)
                    .overlay(
                        Text("2")
                            .font(.rsSmallBold)
                            .foregroundColor(currentStep == .sessionNotes ? .white : .rsTextSecondary)
                    )
                
                Text("Session Notes")
                    .font(.rsSmallBold)
                    .foregroundColor(currentStep == .sessionNotes ? .rsAccent : .rsTextSecondary)
            }
        }
    }
}

// MARK: - Treatment Plans Step View

struct TreatmentPlansStepView: View {
    let treatmentPlans: [RSTreatmentPlan]
    @Binding var targetTrials: [String: RSTargetTrials]
    let isLoading: Bool
    
    @State private var expandedPlans: Set<String> = []
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("Treatment Plans")
                    .font(.rsLargeTitle)
                    .foregroundColor(.rsTextPrimary)
                
                Text("Complete trials for each treatment plan target")
                    .font(.rsBody)
                    .foregroundColor(.rsTextSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, RSLayout.paddingScreen)
            .padding(.top, 8)
            
            if isLoading {
                ProgressView()
                    .padding()
            } else if treatmentPlans.isEmpty {
                RSCard {
                    VStack(spacing: 16) {
                        Image(systemName: "clipboard")
                            .font(.system(size: 40))
                            .foregroundColor(.rsTextSecondary.opacity(0.5))
                        
                        Text("No treatment plans assigned")
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                        
                        Text("No treatment plans have been assigned for this session")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(RSLayout.paddingCard)
                }
                .padding(.horizontal, RSLayout.paddingScreen)
            } else {
                ForEach(treatmentPlans) { plan in
                    TreatmentPlanCard(
                        plan: plan,
                        targetTrials: $targetTrials,
                        isExpanded: expandedPlans.contains(plan.id)
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            if expandedPlans.contains(plan.id) {
                                expandedPlans.remove(plan.id)
                            } else {
                                expandedPlans.insert(plan.id)
                            }
                        }
                    }
                    .padding(.horizontal, RSLayout.paddingScreen)
                }
            }
        }
    }
}

// MARK: - Treatment Plan Card

struct TreatmentPlanCard: View {
    let plan: RSTreatmentPlan
    @Binding var targetTrials: [String: RSTargetTrials]
    let isExpanded: Bool
    let onToggle: () -> Void
    
    var body: some View {
        RSCard {
            VStack(alignment: .leading, spacing: 16) {
                // Header
                Button(action: {
                    HapticFeedback.light()
                    onToggle()
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(plan.title)
                                .font(.rsBodyBold)
                                .foregroundColor(.rsTextPrimary)
                            
                            if let description = plan.description {
                                Text(description)
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                                    .lineLimit(2)
                            }
                        }
                        
                        Spacer()
                        
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.rsSmall)
                            .foregroundColor(.rsAccent)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                // Expanded content
                if isExpanded {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(plan.targets) { target in
                            TargetTrialGrid(
                                target: target,
                                trials: Binding(
                                    get: { targetTrials[target.id] ?? RSTargetTrials(id: UUID().uuidString, targetId: target.id, results: Array(repeating: .na, count: target.trialCount)) },
                                    set: { targetTrials[target.id] = $0 }
                                )
                            )
                        }
                    }
                    .padding(.top, 8)
                }
            }
        }
    }
}

// MARK: - Target Trial Grid

struct TargetTrialGrid: View {
    let target: RSTarget
    @Binding var trials: RSTargetTrials
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(target.name)
                .font(.rsBodyBold)
                .foregroundColor(.rsTextPrimary)
            
            if let instruction = target.instruction {
                Text(instruction)
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
            }
            
            // Trial buttons
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                ForEach(0..<target.trialCount, id: \.self) { index in
                    TrialResultButton(
                        result: Binding(
                            get: { index < trials.results.count ? trials.results[index] : .na },
                            set: { newValue in
                                if index < trials.results.count {
                                    trials.results[index] = newValue
                                }
                            }
                        ),
                        trialNumber: index + 1
                    )
                }
            }
        }
        .padding(RSLayout.paddingCard)
        .background(Color.rsBackground)
        .cornerRadius(RSLayout.cornerRadiusCard)
    }
}

// MARK: - Trial Result Button

struct TrialResultButton: View {
    @Binding var result: RSTrialResult
    let trialNumber: Int
    
    var body: some View {
        Button(action: {
            HapticFeedback.light()
            // Cycle through results: + -> - -> P -> N/A -> +
            switch result {
            case .plus:
                result = .minus
            case .minus:
                result = .prompt
            case .prompt:
                result = .na
            case .na:
                result = .plus
            }
        }) {
            VStack(spacing: 4) {
                Text("\(trialNumber)")
                    .font(.rsSmall)
                    .foregroundColor(.rsTextSecondary)
                
                Text(result.rawValue)
                    .font(.rsBodyBold)
                    .foregroundColor(resultColor)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: result == .na ? 1 : 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var resultColor: Color {
        switch result {
        case .plus:
            return .rsSuccess
        case .minus:
            return .rsError
        case .prompt:
            return .rsAccent
        case .na:
            return .rsTextSecondary
        }
    }
    
    private var backgroundColor: Color {
        switch result {
        case .plus:
            return Color.rsSuccess.opacity(0.1)
        case .minus:
            return Color.rsError.opacity(0.1)
        case .prompt:
            return Color.rsAccent.opacity(0.1)
        case .na:
            return Color.rsBackground
        }
    }
    
    private var borderColor: Color {
        switch result {
        case .plus:
            return .rsSuccess
        case .minus:
            return .rsError
        case .prompt:
            return .rsAccent
        case .na:
            return .rsBorder
        }
    }
}

// MARK: - Session Notes Step View

struct SessionNotesStepView: View {
    let session: Session
    @Binding var whereServicesWere: String
    @Binding var whosInvolved: String
    @Binding var duration: String
    @Binding var endTime: String
    @Binding var goalsWorkedOn: String
    @Binding var behaviorsObserved: String
    @Binding var reinforcersUsed: String
    @Binding var generalComments: String
    @Binding var summary: String
    
    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text("Session Notes")
                    .font(.rsLargeTitle)
                    .foregroundColor(.rsTextPrimary)
                
                Text("Complete session documentation")
                    .font(.rsBody)
                    .foregroundColor(.rsTextSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, RSLayout.paddingScreen)
            .padding(.top, 8)
            
            // Use the same form fields as SessionNoteAssessmentView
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
    }
}
