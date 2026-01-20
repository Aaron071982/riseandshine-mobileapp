//
//  ProfileViewModel.swift
//  RiseAndShine
//
//  Profile view model
//

import Foundation
import SwiftUI
import Combine

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var user: RBTUser?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    var userService: UserServicing
    
    init(userService: UserServicing) {
        self.userService = userService
    }
    
    func loadUser() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedUser = try await userService.fetchCurrentUser()
            user = fetchedUser
        } catch {
            errorMessage = (error as? AppError)?.friendlyMessage ?? "Failed to load profile"
        }
        
        isLoading = false
    }
}

