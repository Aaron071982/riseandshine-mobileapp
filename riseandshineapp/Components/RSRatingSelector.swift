//
//  RSRatingSelector.swift
//  RiseAndShine
//
//  Rating selector component (1-5)
//

import SwiftUI

struct RSRatingSelector: View {
    @Binding var selectedRating: Int?
    let range: ClosedRange<Int>
    
    init(selectedRating: Binding<Int?>, range: ClosedRange<Int> = 1...5) {
        self._selectedRating = selectedRating
        self.range = range
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ForEach(range, id: \.self) { rating in
                Button(action: {
                    HapticFeedback.light()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        if selectedRating == rating {
                            selectedRating = nil
                        } else {
                            selectedRating = rating
                        }
                    }
                }) {
                    Text("\(rating)")
                        .font(.rsBodyBold)
                        .foregroundColor(selectedRating == rating ? .white : .rsTextPrimary)
                        .frame(width: 50, height: 50)
                        .background(selectedRating == rating ? Color.rsAccent : Color.rsBackground)
                        .cornerRadius(12)
                }
            }
        }
    }
}

