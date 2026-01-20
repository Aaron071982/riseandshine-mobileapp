//
//  Router.swift
//  RiseAndShine
//
//  Navigation routing
//

import SwiftUI
import Combine

enum Route {
    case login
    case otp(email: String)
    case enableFaceID
    case faceIDUnlock
    case mainTabs
}

class Router: ObservableObject {
    @Published var currentRoute: Route = .login
}

