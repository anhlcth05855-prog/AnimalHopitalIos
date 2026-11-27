//
//  DraggableToolItem.swift
//  AnimalHospital
//

import SwiftUI

// MARK: - Horizontal Tool Item (Matching Image 3 bottom tray)
struct HorizontalToolItem: View {
    let tool: ToolType
    let isSelected: Bool
    let isRecommended: Bool
    let isBeingDragged: Bool
    let onDragChanged: (CGPoint) -> Void
    let onDragEnded: () -> Void
    let onTap: () -> Void
    
    @State private var pulseAnimation: Bool = false
    
    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                // Pulsing yellow halo if recommended
                if isRecommended {
                    Circle()
                        .stroke(Color.yellow, lineWidth: 3.5)
                        .frame(width: 58, height: 58)
                        .scaleEffect(pulseAnimation ? 1.15 : 0.95)
                        .opacity(pulseAnimation ? 0.9 : 0.4)
                }
                
                // Active green ring if selected
                if isSelected {
                    Circle()
                        .stroke(Color(hex: "#4CAF50"), lineWidth: 3)
                        .frame(width: 56, height: 56)
                }
                
                // Tool Circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isSelected ? [Color(hex: "#E8F5E9"), Color(hex: "#C8E6C9")] : [Color.white, Color(hex: "#F5F5F5")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .shadow(
                        color: isSelected ? Color.green.opacity(0.3) : Color.black.opacity(0.08),
                        radius: 4,
                        y: 2
                    )
                    .scaleEffect(isSelected ? 1.08 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
                
                Text(tool.iconEmoji)
                    .font(.system(size: 26))
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
            }
            .gesture(
                DragGesture(coordinateSpace: .global)
                    .onChanged { value in
                        onDragChanged(value.location)
                    }
                    .onEnded { _ in
                        onDragEnded()
                    }
            )
            .simultaneousGesture(
                TapGesture().onEnded {
                    onTap()
                }
            )
            
            Text(tool.title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? Color(hex: "#2E7D32") : Color(hex: "#37474F"))
                .lineLimit(1)
        }
        .onAppear {
            if isRecommended {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulseAnimation = true
                }
            }
        }
    }
}

typealias DraggableToolItem = HorizontalToolItem
