//
//  GermLaserOverlay.swift
//  AnimalHospital
//

import SwiftUI

struct GermLaserOverlay: View {
    let germsLeft: Int
    let onPopGerm: (Int) -> Void
    let onClose: () -> Void
    
    // Germ positions inside the lens
    @State private var germOffsets: [CGSize] = [
        CGSize(width: -45, height: -40),
        CGSize(width: 45, height: -35),
        CGSize(width: -25, height: 45),
        CGSize(width: 50, height: 35)
    ]
    
    @State private var aliveGerms: [Bool] = [true, true, true, true]
    @State private var lensScale: CGFloat = 0.5
    
    var body: some View {
        ZStack {
            // Darkened backdrop
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    // Tap outside to close
                    onClose()
                }
            
            VStack(spacing: 16) {
                // Header prompt
                Text("🔍 Chạm để diệt vi khuẩn!")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.purple.opacity(0.85)))
                
                // Magnifying Glass Lens
                ZStack {
                    // Outer Lens rim
                    Circle()
                        .stroke(Color.cyan, lineWidth: 10)
                        .background(Circle().fill(Color.blue.opacity(0.15)))
                        .frame(width: 270, height: 270)
                        .shadow(color: Color.cyan.opacity(0.5), radius: 16)
                    
                    // Crosshair / Grid inside lens
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        .frame(width: 180, height: 180)
                    
                    // Germ characters
                    ForEach(0..<4, id: \.self) { index in
                        if aliveGerms[index] {
                            AnimatedGermItem(index: index) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                                    aliveGerms[index] = false
                                }
                                onPopGerm(index)
                            }
                            .offset(germOffsets[index])
                        }
                    }
                }
                .scaleEffect(lensScale)
                
                Text("Còn lại: \(germsLeft) vi khuẩn")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                lensScale = 1.0
            }
        }
    }
}

struct AnimatedGermItem: View {
    let index: Int
    let onHit: () -> Void
    
    @State private var wiggle: Bool = false
    
    private var germEmoji: String {
        let emojis = ["👾", "🦠", "🧫", "🐛"]
        return emojis[index % emojis.count]
    }
    
    var body: some View {
        Button(action: onHit) {
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 58, height: 58)
                
                Text(germEmoji)
                    .font(.system(size: 42))
                    .rotationEffect(.degrees(wiggle ? 12 : -12))
            }
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6 + Double(index) * 0.1).repeatForever(autoreverses: true)) {
                wiggle = true
            }
        }
    }
}

