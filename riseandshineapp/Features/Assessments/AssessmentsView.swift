//
//  AssessmentsView.swift
//  RiseAndShine
//
//  Assessments tab view
//

import SwiftUI

struct AssessmentsView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel: AssessmentsViewModel
    @State private var clients: [String: Client] = [:]
    
    init() {
        _viewModel = StateObject(wrappedValue: AssessmentsViewModel(scheduleService: MockScheduleService()))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                if viewModel.isLoading {
                    ProgressView()
                        .padding()
                } else if viewModel.todaySessions.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Spacer()
                            .frame(height: 100)
                        
                        Image(systemName: "clipboard")
                            .font(.system(size: 60))
                            .foregroundColor(.textTertiary)
                        
                        Text("No assessments available")
                            .font(.headline)
                            .foregroundColor(.textPrimary)
                        
                        Text("You don't have any sessions scheduled for today")
                            .font(.body)
                            .foregroundColor(.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    VStack(spacing: 16) {
                        SectionHeader(title: "Today's Clients")
                        
                        ForEach(viewModel.todaySessions) { session in
                            let clientName = clients[session.clientId]?.fullName ?? "Client"
                            
                            NavigationLink(destination: AssessmentDetailView(session: session, clientName: clientName)) {
                                CardView {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text(clientName)
                                                .font(.headline)
                                                .foregroundColor(.textPrimary)
                                            
                                            Text("\(session.startTime) - \(session.endTime)")
                                                .font(.bodySmall)
                                                .foregroundColor(.textSecondary)
                                            
                                            Text(session.locationName)
                                                .font(.caption)
                                                .foregroundColor(.textTertiary)
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.textTertiary)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .background(Color.backgroundSecondary)
            .navigationTitle("Assessments")
            .onAppear {
                viewModel.scheduleService = appContainer.scheduleService
                Task {
                    await viewModel.loadTodaySessions()
                    await loadClients()
                }
            }
        }
    }
    
    private func loadClients() async {
        clients = [
            "client-1": Client(id: "client-1", fullName: "Alex Martinez", initials: "AM", notes: nil),
            "client-2": Client(id: "client-2", fullName: "Jordan Taylor", initials: "JT", notes: nil),
            "client-3": Client(id: "client-3", fullName: "Casey Kim", initials: "CK", notes: nil)
        ]
    }
}

