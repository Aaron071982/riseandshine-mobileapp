//
//  MainTabView.swift
//  RiseAndShine
//
//  Main tab navigation - enhanced with animations
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @State private var previousTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)
            
            AssessmentsListView()
                .tabItem {
                    Label("Assessments", systemImage: selectedTab == 1 ? "clipboard.fill" : "clipboard")
                }
                .tag(1)
            
            CalendarView()
                .tabItem {
                    Label("Calendar", systemImage: selectedTab == 2 ? "calendar" : "calendar")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: selectedTab == 3 ? "person.fill" : "person")
                }
                .tag(3)
        }
        .accentColor(.rsAccent)
        .onChange(of: selectedTab) { oldValue, newValue in
            if newValue != previousTab {
                HapticFeedback.light()
                previousTab = newValue
            }
        }
        .onAppear {
            // Customize tab bar appearance
            #if os(iOS)
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .white
            appearance.shadowColor = UIColor.black.withAlphaComponent(0.1)
            
            // Selected state
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(red: 0.976, green: 0.451, blue: 0.086, alpha: 1.0) // rsAccent
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(red: 0.976, green: 0.451, blue: 0.086, alpha: 1.0)
            ]
            
            // Normal state
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor.gray.withAlphaComponent(0.9)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.gray.withAlphaComponent(0.9)
            ]
            
            UITabBar.appearance().standardAppearance = appearance
            if #available(iOS 15.0, *) {
                UITabBar.appearance().scrollEdgeAppearance = appearance
            }
            #endif
        }
    }
}

// Assessments list view (entry point)
struct AssessmentsListView: View {
    @EnvironmentObject var appContainer: AppContainer
    @EnvironmentObject var appState: AppState
    
    @State private var eligibleSessions: [Session] = []
    @State private var recentAssessments: [AssessmentSubmission] = []
    @State private var allTemplates: [RSAssessmentTemplate] = []
    @State private var isLoading = false
    @State private var hasAppeared = false
    @State private var selectedSession: Session?
    @State private var selectedTemplate: RSAssessmentTemplate?
    @State private var clients: [String: Client] = [:]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.white
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Orange top bar with branding
                    RSTopBar()
                    
                    ScrollView {
                        VStack(spacing: 24) {
                            // Large title
                            HStack {
                                Text("Assessments")
                                    .font(.rsLargeTitle)
                                    .foregroundColor(.rsTextPrimary)
                                Spacer()
                            }
                            .padding(.horizontal, RSLayout.paddingScreen)
                            .padding(.top, 20)
                            
                            // Select a Session section
                            if !eligibleSessions.isEmpty {
                                VStack(alignment: .leading, spacing: 16) {
                                    RSSectionHeader("Select a Session")
                                        .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    ForEach(eligibleSessions.prefix(3)) { session in
                                        let clientName = clients[session.clientId]?.fullName ?? "Client"
                                        
                                        Button(action: {
                                            HapticFeedback.light()
                                            selectedSession = session
                                        }) {
                                            AssessmentSessionCard(session: session, clientName: clientName)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .opacity(hasAppeared ? 1 : 0)
                                .offset(y: hasAppeared ? 0 : 20)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: hasAppeared)
                            }
                            
                            // Recent Assessments section
                            if !recentAssessments.isEmpty {
                                VStack(alignment: .leading, spacing: 16) {
                                    HStack {
                                        RSSectionHeader("Recent Assessments")
                                        
                                        Spacer()
                                        
                                        Button("View All") {
                                            HapticFeedback.light()
                                            // Navigate to full history
                                        }
                                        .font(.rsSmallBold)
                                        .foregroundColor(.rsAccent)
                                    }
                                    .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    ForEach(recentAssessments.prefix(5)) { submission in
                                        RecentAssessmentCard(submission: submission)
                                    }
                                }
                                .opacity(hasAppeared ? 1 : 0)
                                .offset(y: hasAppeared ? 0 : 20)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: hasAppeared)
                            }
                            
                            // Optional Forms section
                            if !allTemplates.isEmpty {
                                VStack(alignment: .leading, spacing: 16) {
                                    RSSectionHeader("Optional Forms")
                                        .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    Text("Additional assessment forms (optional)")
                                        .font(.rsSmall)
                                        .foregroundColor(.rsTextSecondary)
                                        .padding(.horizontal, RSLayout.paddingScreen)
                                    
                                    ForEach(allTemplates) { template in
                                        Button(action: {
                                            HapticFeedback.light()
                                            selectedTemplate = template
                                        }) {
                                            AssessmentTemplateCard(template: template)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .opacity(hasAppeared ? 1 : 0)
                                .offset(y: hasAppeared ? 0 : 20)
                                .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: hasAppeared)
                            }
                            
                            // Empty state if no eligible sessions
                            if eligibleSessions.isEmpty && recentAssessments.isEmpty && allTemplates.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "clipboard.badge.plus")
                                        .font(.system(size: 50))
                                        .foregroundColor(.rsTextSecondary.opacity(0.5))
                                    
                                    Text("No assessments available")
                                        .font(.rsSectionHeader)
                                        .foregroundColor(.rsTextPrimary)
                                    
                                    Text("Complete a session to start an assessment")
                                        .font(.rsBody)
                                        .foregroundColor(.rsTextSecondary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.vertical, 60)
                            }
                        }
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                hasAppeared = true
                Task {
                    await loadData()
                }
            }
            .sheet(item: $selectedSession) { session in
                let clientName = clients[session.clientId]?.fullName ?? "Client"
                AssessmentFlowView(session: session, clientName: clientName)
                    .environmentObject(appContainer)
                    .environmentObject(appState)
            }
            .fullScreenCover(item: $selectedTemplate) { template in
                AssessmentFormRouter(template: template, sessionId: nil)
            }
        }
    }
    
    @MainActor
    private func loadData() async {
        isLoading = true
        
        // Load eligible sessions (today's scheduled or completed)
        do {
            let today = Date()
            let sessions = try await appContainer.scheduleService.fetchSessions(forDate: today)
            eligibleSessions = sessions.filter { $0.status == .scheduled || $0.status == .completed }
                .sorted { session1, session2 in
                    guard let time1 = parseTime(session1.startTime),
                          let time2 = parseTime(session2.startTime) else {
                        return false
                    }
                    return time1 < time2
                }
        } catch {
            // Handle error
        }
        
        // Load recent assessments
        do {
            recentAssessments = try await appContainer.assessmentService.fetchRecentAssessments(limit: 5)
        } catch {
            // Handle error
        }
        
        // Load all templates
        do {
            allTemplates = try await appContainer.assessmentService.fetchTemplates(forSession: nil)
        } catch {
            // Handle error
        }
        
        // Load clients
        loadClients()
        
        isLoading = false
    }
    
    private func parseTime(_ timeString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.date(from: timeString)
    }
    
    private func loadClients() {
        clients = [
            "client-1": Client(id: "client-1", fullName: "Alex Martinez", initials: "AM", notes: nil),
            "client-2": Client(id: "client-2", fullName: "Jordan Taylor", initials: "JT", notes: nil),
            "client-3": Client(id: "client-3", fullName: "Casey Kim", initials: "CK", notes: nil)
        ]
    }
}

// Assessment Session Card
struct AssessmentSessionCard: View {
    let session: Session
    let clientName: String
    
    var body: some View {
        RSCard {
            HStack(spacing: 16) {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.rsAccent)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(clientName)
                        .font(.rsBodyBold)
                        .foregroundColor(.rsTextPrimary)
                    
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.rsTextSecondary)
                            Text("\(formatTime(session.startTime)) - \(formatTime(session.endTime))")
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                        
                        Text("•")
                            .foregroundColor(.rsTextSecondary)
                        
                        HStack(spacing: 4) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.rsTextSecondary)
                            Text(session.locationName)
                                .font(.rsSmall)
                                .foregroundColor(.rsTextSecondary)
                        }
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 8) {
                    RSPill(
                        session.status.rawValue.capitalized,
                        style: session.status == .completed ? .completed : .scheduled
                    )
                    
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.rsAccent)
                }
            }
        }
        .padding(.horizontal, RSLayout.paddingScreen)
    }
    
    private func formatTime(_ timeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        }
        
        return timeString
    }
}

// Recent Assessment Card
struct RecentAssessmentCard: View {
    let submission: AssessmentSubmission
    
    private var templateName: String {
        // Get template name from submission
        let templates = RSMockData.shared.assessmentTemplates
        return templates.first(where: { $0.id == submission.templateId })?.title ?? "Assessment"
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: submission.submittedAt)
    }
    
    var body: some View {
        RSCard {
            HStack(spacing: 16) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.rsAccent)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(templateName)
                        .font(.rsBodyBold)
                        .foregroundColor(.rsTextPrimary)
                    
                    Text(formattedDate)
                        .font(.rsSmall)
                        .foregroundColor(.rsTextSecondary)
                }
                
                Spacer()
                
                RSPill("Submitted", style: .completed)
            }
        }
        .padding(.horizontal, RSLayout.paddingScreen)
    }
}

// Assessment Template Card
struct AssessmentTemplateCard: View {
    let template: RSAssessmentTemplate
    
    var body: some View {
        RSCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(template.title)
                            .font(.rsBodyBold)
                            .foregroundColor(.rsTextPrimary)
                        
                        Text(template.subtitle)
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 8) {
                        Text("\(template.questionCount) questions")
                            .font(.rsSmall)
                            .foregroundColor(.rsTextSecondary)
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14))
                            .foregroundColor(.rsAccent)
                    }
                }
            }
        }
        .padding(.horizontal, RSLayout.paddingScreen)
    }
}

// Assessment Form Router - routes to appropriate form based on template type
struct AssessmentFormRouter: View {
    let template: RSAssessmentTemplate
    let sessionId: String?
    @Environment(\.dismiss) var dismiss
    
    init(template: RSAssessmentTemplate, sessionId: String? = nil) {
        self.template = template
        self.sessionId = sessionId
    }
    
    var body: some View {
        Group {
            switch template.type {
            case .sessionProgress:
                // Redirect to Session Notes (legacy support)
                SessionNoteAssessmentView(template: template, sessionId: sessionId)
            case .behavioral:
                BehavioralAssessmentView(template: template, sessionId: sessionId)
            case .abcIncident:
                ABCIncidentAssessmentView(template: template, sessionId: sessionId)
            case .skillAcquisition:
                SkillAcquisitionAssessmentView(template: template, sessionId: sessionId)
            case .preferenceAssessment:
                PreferenceAssessmentView(template: template, sessionId: sessionId)
            case .sessionNote:
                SessionNoteAssessmentView(template: template, sessionId: sessionId)
            case .safetyIncident:
                SafetyIncidentAssessmentView(template: template, sessionId: sessionId)
            }
        }
    }
}
