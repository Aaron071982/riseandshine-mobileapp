//
//  CardView.swift
//  RiseAndShine
//
//  Card container component
//

import SwiftUI

struct CardView<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        content
            .padding(20)
            .background(Color.backgroundPrimary)
            .cornerRadius(20)
            .shadow(color: Color.cardShadow, radius: 8, x: 0, y: 4)
    }
}

