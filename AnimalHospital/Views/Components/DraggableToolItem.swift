//
//  DraggableToolItem.swift
//  AnimalHospital
//

import SwiftUI

// MARK: - Vertical Tool Slot (Matching Image 3 Right Medical Shelf)
struct VerticalToolSlot: View {
    let tool: ToolType
    let isSelected: Bool
    let isRecommended: Bool
    let isBeingDragged: Bool
    let onDragChanged: (CGPoint) -> Void
    let onDragEnded: () -> Void
    let onTap: () -> Void
    
    @State private var pulse: Bool = false
    
    var body: some View {
        ZStack {
            // Recommendation Pulse Halo
            if isRecommended {
                Circle()
                    .stroke(Color.yellow, lineWidth: 3)
                    .frame(width: 50, height: 50)
                    .scaleEffect(pulse ? 1.15 : 0.95)
                    .opacity(pulse ? 0.9 : 0.4)
            }
            
            // Selection Ring
            if isSelected {
                Circle()
                    .stroke(Color(hex: "#4CAF50"), lineWidth: 2.5)
                    .frame(width: 48, height: 48)
            }
            
            // Circular Tool Background
            Circle()
                .fill(
                    isSelected
                    ? LinearGradient(colors: [Color(hex: "#E8F5E9"), Color(hex: "#C8E6C9")], startPoint: .top, endPoint: .bottom)
                    : LinearGradient(colors: [Color.white, Color(hex: "#F5F5F5")], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 44, height: 44)
                .shadow(color: isSelected ? Color.green.opacity(0.3) : Color.black.opacity(0.08), radius: 3, y: 1)
                .opacity(isBeingDragged ? 0.35 : 1.0)
            
            // Tool Emoji Icon
            Text(tool.iconEmoji)
                .font(.system(size: 24))
                .scaleEffect(isSelected ? 1.1 : 1.0)
                .opacity(isBeingDragged ? 0.35 : 1.0)
        }
        .frame(width: 50, height: 46)
        .contentShape(Circle())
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
        .onAppear {
            if isRecommended {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
    }
}

// MARK: - Horizontal Tool Item (For any horizontal dock usage)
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
                if isRecommended {
                    Circle()
                        .stroke(Color.yellow, lineWidth: 3.5)
                        .frame(width: 54, height: 54)
                        .scaleEffect(pulseAnimation ? 1.15 : 0.95)
                        .opacity(pulseAnimation ? 0.9 : 0.4)
                }
                
                if isSelected {
                    Circle()
                        .stroke(Color(hex: "#4CAF50"), lineWidth: 3)
                        .frame(width: 52, height: 52)
                }
                
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isSelected ? [Color(hex: "#E8F5E9"), Color(hex: "#C8E6C9")] : [Color.white, Color(hex: "#F5F5F5")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)
                    .shadow(
                        color: isSelected ? Color.green.opacity(0.3) : Color.black.opacity(0.08),
                        radius: 3,
                        y: 1
                    )
                    .scaleEffect(isSelected ? 1.08 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
                
                Text(tool.iconEmoji)
                    .font(.system(size: 24))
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
                .font(.system(size: 10, weight: .semibold, design: .rounded))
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

typealias DraggableToolItem = VerticalToolSlot
