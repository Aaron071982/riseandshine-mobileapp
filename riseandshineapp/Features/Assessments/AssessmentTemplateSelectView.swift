//
//  AssessmentTemplateSelectView.swift
//  RiseAndShine
//
//  Assessment template selection screen
//

import SwiftUI

struct AssessmentTemplateSelectView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    let session: Session
    @State private var selectedTemplate: RSAssessmentTemplate?
    
    private let mockData = RSMockData.shared
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Session summary card
                    RSSessionHeaderCard(
                        clientName: session.clientId, // TODO: Fetch actual client name from service
                        timeRange: "\(formatTime(session.startTime)) - \(formatTime(session.endTime))",
                        location: session.locationName
                    )
                    .padding(.horizontal, RSLayout.paddingScreen)
                    .padding(.top, 8)
                    
                    // Section header
                    RSSectionHeader("Select Assessment Template")
                        .padding(.horizontal, RSLayout.paddingScreen)
                    
                    // Template cards
                    ForEach(mockData.assessmentTemplates) { template in
                        RSCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(template.title)
                                        .font(.rsBodyBold)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    Text(template.subtitle)
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                    
                                    Text("\(template.questionCount) questions")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                }
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.rsSmall)
                                    .foregroundColor(.rsTextSecondary)
                            }
                        }
                        .padding(.horizontal, RSLayout.paddingScreen)
                        .onTapGesture {
                            HapticFeedback.light()
                            selectedTemplate = template
                        }
                        .scaleEffect(selectedTemplate?.id == template.id ? 0.98 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selectedTemplate?.id)
                    }
                }
                .padding(.bottom, 100)
            }
            .background(Color.rsBackground)
            .navigationTitle("Assessment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        HapticFeedback.light()
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.rsAccent)
                    }
                }
            }
            .fullScreenCover(item: $selectedTemplate) { template in
                AssessmentFormRouter(template: template, sessionId: session.id)
                    .environmentObject(appContainer)
                    .environmentObject(appState)
            }
        }
    }
    
    private func formatTime(_ timeString: String) -> String {
        // Convert HH:mm to 12-hour format
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        return timeString
    }
}

