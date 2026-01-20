//
//  RSChipSelector.swift
//  RiseAndShine
//
//  Multi-select chip selector component
//

import SwiftUI

struct RSChipSelector: View {
    let options: [String]
    @Binding var selectedOptions: Set<String>
    let allowMultiple: Bool
    
    init(options: [String], selectedOptions: Binding<Set<String>>, allowMultiple: Bool = true) {
        self.options = options
        self._selectedOptions = selectedOptions
        self.allowMultiple = allowMultiple
    }
    
    var body: some View {
        FlowLayout(spacing: 10) {
            ForEach(options, id: \.self) { option in
                ChipButton(
                    text: option,
                    isSelected: selectedOptions.contains(option)
                ) {
                    HapticFeedback.light()
                    if allowMultiple {
                        if selectedOptions.contains(option) {
                            selectedOptions.remove(option)
                        } else {
                            selectedOptions.insert(option)
                        }
                    } else {
                        if selectedOptions.contains(option) {
                            selectedOptions.removeAll()
                        } else {
                            selectedOptions = [option]
                        }
                    }
                }
            }
        }
    }
}

struct ChipButton: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.rsSmallBold)
                .foregroundColor(isSelected ? .white : .rsTextPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: RSLayout.cornerRadiusPill)
                        .fill(isSelected ? Color.rsAccent : Color.rsBackground)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: RSLayout.cornerRadiusPill)
                        .stroke(isSelected ? Color.rsAccent : Color.rsBorder, lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Flow layout helper for wrapping chips
struct FlowLayout: Layout {
    let spacing: CGFloat
    
    init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var maxWidth: CGFloat = 0
        
        for size in sizes {
            if currentX + size.width > (proposal.width ?? .infinity) && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
            maxWidth = max(maxWidth, currentX - spacing)
        }
        
        return CGSize(width: maxWidth, height: currentY + lineHeight)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        var currentX: CGFloat = bounds.minX
        var currentY: CGFloat = bounds.minY
        var lineHeight: CGFloat = 0
        
        for (index, subview) in subviews.enumerated() {
            let size = sizes[index]
            
            if currentX + size.width > bounds.maxX && currentX > bounds.minX {
                currentX = bounds.minX
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: .unspecified)
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }
    }
}


