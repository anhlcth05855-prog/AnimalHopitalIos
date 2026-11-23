//
//  AnimalCharacterView.swift
//  AnimalHospital
//

import SwiftUI

struct AnimalCharacterView: View {
    let animalType: AnimalType
    var isSad: Bool = true
    var isEating: Bool = false
    var isCelebrating: Bool = false
    var wounds: [WoundItem] = []
    
    @State private var bounceAnimation: Bool = false
    @State private var earWiggle: Bool = false
    
    var body: some View {
        ZStack {
            // Shadow under animal
            Capsule()
                .fill(Color.black.opacity(0.12))
                .frame(width: 260, height: 40)
                .offset(y: 130)
                .scaleEffect(bounceAnimation ? 1.05 : 0.95)
            
            // Animal Character Illustration Box
            VStack(spacing: 4) {
                // Main Animated Face/Body Avatar
                ZStack {
                    // Soft Glowing Background Halo
                    Circle()
                        .fill(animalType.primaryColor.opacity(0.25))
                        .frame(width: 230, height: 230)
                        .scaleEffect(bounceAnimation ? 1.03 : 0.97)
                    
                    // Large Character Face Display
                    Text(animalType.iconEmoji)
                        .font(.system(size: 150))
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 6)
                        .offset(y: bounceAnimation ? -8 : 0)
                        .rotationEffect(.degrees(earWiggle ? 3 : -3))
                    
                    // Expression overlay (tears when sad, sparkles when celebrating, nom-nom heart when eating)
                    if isEating {
                        Text("❤️")
                            .font(.system(size: 40))
                            .offset(x: 50, y: -60)
                            .transition(.scale)
                    } else if isCelebrating {
                        Text("⭐")
                            .font(.system(size: 42))
                            .offset(x: -50, y: -60)
                    } else if isSad {
                        Text("💧")
                            .font(.system(size: 32))
                            .offset(x: 48, y: -10)
                    }
                    
                    // Render Active Wounds directly on character body
                    ForEach(wounds) { wound in
                        if !wound.isResolved {
                            WoundBadgeView(wound: wound)
                                .position(
                                    x: 230 * wound.position.x,
                                    y: 230 * wound.position.y
                                )
                        } else if wound.kind == .rawScratch {
                            // Bandage badge on healed scratch
                            Text("🩹")
                                .font(.system(size: 28))
                                .position(
                                    x: 230 * wound.position.x,
                                    y: 230 * wound.position.y
                                )
                                .transition(.scale)
                        }
                    }
                }
                .frame(width: 230, height: 230)
                
                // Animal Name Banner
                Text(animalType.displayName)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.9))
                            .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
                    )
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                bounceAnimation = true
                earWiggle = true
            }
        }
    }
}

// MARK: - Wound Badge
struct WoundBadgeView: View {
    let wound: WoundItem
    @State private var pulse: Bool = false
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color.red.opacity(0.2))
                .frame(width: 44, height: 44)
                .scaleEffect(pulse ? 1.25 : 0.95)
            
            Text(wound.iconEmoji)
                .font(.system(size: 28))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

