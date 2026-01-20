//
//  AssessmentDetailView.swift
//  RiseAndShine
//
//  Assessment detail - template selection
//

import SwiftUI

struct AssessmentDetailView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    let session: Session
    let clientName: String
    @State private var templates: [RSAssessmentTemplate] = []
    @State private var isLoading = false
    @State private var selectedTemplate: RSAssessmentTemplate?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Session info card
                CardView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(clientName)
                            .font(.title3)
                            .foregroundColor(.textPrimary)
                        
                        Text("\(session.startTime) - \(session.endTime)")
                            .font(.body)
                            .foregroundColor(.textSecondary)
                        
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.textTertiary)
                            Text(session.locationName)
                                .font(.caption)
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                if isLoading {
                    ProgressView()
                        .padding()
                } else if templates.isEmpty {
                    Text("No assessment templates available")
                        .font(.body)
                        .foregroundColor(.textSecondary)
                        .padding()
                } else {
                    VStack(spacing: 16) {
                        SectionHeader(title: "Select Assessment Template")
                        
                        ForEach(templates) { template in
                            Button(action: {
                                selectedTemplate = template
                            }) {
                                CardView {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text(template.title)
                                            .font(.headline)
                                            .foregroundColor(.textPrimary)
                                        
                                        Text(template.subtitle)
                                            .font(.bodySmall)
                                            .foregroundColor(.textSecondary)
                                        
                                        Text("\(template.questionCount) questions")
                                            .font(.caption)
                                            .foregroundColor(.textTertiary)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }
            }
        }
        .background(Color.backgroundSecondary)
        .navigationTitle("Assessment")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onAppear {
            loadTemplates()
        }
        .fullScreenCover(item: $selectedTemplate) { template in
            AssessmentFormRouter(template: template, sessionId: session.id)
                .environmentObject(appContainer)
                .environmentObject(appState)
        }
    }
    
    private func loadTemplates() {
        isLoading = true
        Task {
            do {
                let fetchedTemplates = try await appContainer.assessmentService.fetchTemplates(forSession: session.id)
                await MainActor.run {
                    templates = fetchedTemplates
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    appState.showToast("Failed to load templates", type: .error)
                }
            }
        }
    }
}

