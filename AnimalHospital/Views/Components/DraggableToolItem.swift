//
//  DraggableToolItem.swift
//  AnimalHospital
//

import SwiftUI

struct DraggableToolItem: View {
    let tool: ToolType
    let isSelected: Bool
    let isRecommended: Bool
    let isBeingDragged: Bool
    let onDragChanged: (CGPoint) -> Void
    let onDragEnded: () -> Void
    let onTap: () -> Void
    
    @State private var pulseAnimation: Bool = false
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Pulsing glow if recommended for current wound
                if isRecommended {
                    Circle()
                        .stroke(Color.yellow, lineWidth: 4)
                        .frame(width: 82, height: 82)
                        .scaleEffect(pulseAnimation ? 1.15 : 0.95)
                        .opacity(pulseAnimation ? 0.9 : 0.4)
                }
                
                // Active selection ring
                if isSelected {
                    Circle()
                        .stroke(Color.green, lineWidth: 3.5)
                        .frame(width: 80, height: 80)
                }
                
                // Tool Background Bubble
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isSelected ? [Color.green.opacity(0.85), Color.mint] : [Color.white, Color(UIColor.systemGray6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 74, height: 74)
                    .shadow(
                        color: isSelected ? Color.green.opacity(0.4) : Color.black.opacity(0.12),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: 3
                    )
                    .scaleEffect(isSelected ? 1.08 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
                
                // Tool Emoji
                Text(tool.iconEmoji)
                    .font(.system(size: 38))
                    .scaleEffect(isSelected ? 1.12 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
            }
            // Drag gesture broadcasts global finger position to top-level overlay
            // No local offset applied here to prevent ScrollView clipping!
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
            
            // Name of tool
            Text(tool.title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? Color(hex: "#1B5E20") : .primary)
                .multilineTextAlignment(.center)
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
