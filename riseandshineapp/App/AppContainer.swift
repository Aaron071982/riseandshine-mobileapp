//
//  AppContainer.swift
//  RiseAndShine
//
//  Dependency injection container
//

import Foundation
import Combine

class AppContainer: ObservableObject {
    // Services
    let authService: AuthServicing
    let userService: UserServicing
    let scheduleService: ScheduleServicing
    let assessmentService: AssessmentServicing
    let availabilityService: AvailabilityServicing
    let treatmentPlanService: TreatmentPlanServicing
    let clinicalDocumentationService: ClinicalDocumentationServicing
    
    // Utilities
    let keychainManager: KeychainManager
    let biometricManager: BiometricManager
    let notificationManager: NotificationManager
    
    init() {
        // Initialize utilities
        keychainManager = KeychainManager()
        biometricManager = BiometricManager()
        notificationManager = NotificationManager.shared
        
        // Initialize services (mock for MVP)
        authService = MockAuthService()
        userService = MockUserService()
        scheduleService = MockScheduleService()
        assessmentService = MockAssessmentService()
        availabilityService = MockAvailabilityService()
        treatmentPlanService = MockTreatmentPlanService()
        clinicalDocumentationService = MockClinicalDocumentationService()
    }
}

