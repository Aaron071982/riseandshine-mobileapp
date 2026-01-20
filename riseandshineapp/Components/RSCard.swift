//
//  RSCard.swift
//  RiseAndShine
//
//  Reusable card component
//

import SwiftUI

struct RSCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
        }
        .padding(RSLayout.paddingCard)
        .background(Color.rsCard)
        .cornerRadius(RSLayout.cornerRadiusCard)
        .shadow(color: RSLayout.shadowColor, radius: RSLayout.shadowRadius, x: 0, y: RSLayout.shadowY)
    }
}


