//
//  DraggableToolItem.swift
//  AnimalHospital
//

import SwiftUI

struct DraggableToolItem: View {
    let tool: ToolType
    let isSelected: Bool
    let isRecommended: Bool
    let onDragChanged: (CGSize, CGPoint) -> Void
    let onDragEnded: () -> Void
    let onTap: () -> Void
    
    @State private var dragOffset: CGSize = .zero
    @State private var isActivelyDragging: Bool = false
    @State private var pulseAnimation: Bool = false
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Glow if recommended for current wound
                if isRecommended {
                    Circle()
                        .stroke(Color.yellow, lineWidth: 4)
                        .frame(width: 82, height: 82)
                        .scaleEffect(pulseAnimation ? 1.15 : 0.95)
                        .opacity(pulseAnimation ? 0.9 : 0.4)
                }
                
                // Tool Background Bubble
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isSelected ? [Color.green.opacity(0.8), Color.mint] : [Color.white, Color(UIColor.systemGray6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 74, height: 74)
                    .shadow(
                        color: isActivelyDragging ? Color.blue.opacity(0.4) : Color.black.opacity(0.12),
                        radius: isActivelyDragging ? 12 : 5,
                        x: 0,
                        y: isActivelyDragging ? 8 : 4
                    )
                    .scaleEffect(isActivelyDragging ? 1.25 : 1.0)
                
                // Tool Emoji
                Text(tool.iconEmoji)
                    .font(.system(size: 38))
                    .scaleEffect(isActivelyDragging ? 1.2 : 1.0)
            }
            // Drag gesture
            .offset(dragOffset)
            .gesture(
                DragGesture(coordinateSpace: .global)
                    .onChanged { value in
                        isActivelyDragging = true
                        dragOffset = value.translation
                        onDragChanged(value.translation, value.location)
                    }
                    .onEnded { _ in
                        isActivelyDragging = false
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                            dragOffset = .zero
                        }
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
                .foregroundColor(.primary)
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

