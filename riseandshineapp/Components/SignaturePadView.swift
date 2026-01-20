//
//  SignaturePadView.swift
//  RiseAndShine
//
//  Signature pad component with drawing canvas
//

import SwiftUI

struct SignaturePadView: View {
    @Binding var signatureImage: UIImage?
    @Binding var strokeCount: Int
    
    @State private var paths: [Path] = []
    @State private var currentPath: Path?
    @State private var lastPoint: CGPoint?
    @State private var isDrawing = false
    
    private let lineWidth: CGFloat = 3.0
    
    var body: some View {
        ZStack {
            // White card background
            RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                .fill(Color.rsCard)
                .overlay(
                    RoundedRectangle(cornerRadius: RSLayout.cornerRadiusCard)
                        .stroke(Color.rsBorder, lineWidth: 2)
                )
            
            // Drawing canvas
            ZStack {
                // Draw completed paths
                ForEach(0..<paths.count, id: \.self) { index in
                    paths[index]
                        .stroke(Color.rsTextPrimary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                }
                
                // Draw current path
                if let currentPath = currentPath {
                    currentPath
                        .stroke(Color.rsTextPrimary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
                }
            }
            .frame(height: 200)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let point = value.location
                        
                        if lastPoint != nil {
                            // Continue drawing - add line from last point to current
                            var path = currentPath ?? Path()
                            path.addLine(to: point)
                            currentPath = path
                        } else {
                            // Start new stroke
                            var newPath = Path()
                            newPath.move(to: point)
                            currentPath = newPath
                            if !isDrawing {
                                isDrawing = true
                                strokeCount += 1
                            }
                        }
                        
                        lastPoint = point
                    }
                    .onEnded { _ in
                        // Save current path to completed paths
                        if let path = currentPath {
                            paths.append(path)
                        }
                        currentPath = nil
                        lastPoint = nil
                        isDrawing = false
                        // Export signature after each stroke ends
                        Task { @MainActor in
                            exportSignature()
                        }
                    }
            )
            
            // Placeholder text when empty
            if paths.isEmpty && currentPath == nil {
                VStack {
                    Image(systemName: "signature")
                        .font(.system(size: 40))
                        .foregroundColor(.rsTextSecondary.opacity(0.3))
                    
                    Text("Sign here")
                        .font(.rsBody)
                        .foregroundColor(.rsTextSecondary.opacity(0.5))
                }
            }
        }
        .frame(height: 200)
    }
    
    func clear() {
        paths.removeAll()
        currentPath = nil
        lastPoint = nil
        isDrawing = false
        strokeCount = 0
        signatureImage = nil
    }
    
    /// Export signature as PNG data
    private func exportSignature() {
        let renderer = ImageRenderer(content: signatureCanvasView)
        renderer.scale = 2.0 // Retina quality
        
        if let uiImage = renderer.uiImage {
            signatureImage = uiImage
        }
    }
    
    private var signatureCanvasView: some View {
        ZStack {
            Color.white
            
            ForEach(0..<paths.count, id: \.self) { index in
                paths[index]
                    .stroke(Color.black, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
            
            if let currentPath = currentPath {
                currentPath
                    .stroke(Color.black, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: 800, height: 200)
    }
    
    /// Get signature as PNG data (uses already exported image)
    func getPNGData() -> Data? {
        guard let image = signatureImage else { return nil }
        return image.pngData()
    }
}

