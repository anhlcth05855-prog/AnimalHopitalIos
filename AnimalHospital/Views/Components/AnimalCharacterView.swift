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
    var onTapWound: ((Int) -> Void)? = nil
    
    @State private var bounceAnimation: Bool = false
    
    var body: some View {
        ZStack {
            // Shadow under animal
            Capsule()
                .fill(Color.black.opacity(0.08))
                .frame(width: 210, height: 28)
                .offset(y: 105)
                .scaleEffect(bounceAnimation ? 1.04 : 0.96)
            
            // Procedural Vector Chibi Animal (Matching reference screenshots)
            ZStack {
                ProceduralAnimalShapeView(
                    animalType: animalType,
                    expression: isSad ? .sad : .happy,
                    isChewing: isEating,
                    isJumping: isCelebrating
                )
                .frame(width: 210, height: 210)
                
                // Render Active Wounds directly on character body
                ForEach(Array(wounds.enumerated()), id: \.element.id) { index, wound in
                    if !wound.isResolved {
                        Button(action: {
                            onTapWound?(index)
                        }) {
                            WoundBadgeView(wound: wound)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .position(
                            x: 210 * wound.position.x,
                            y: 210 * wound.position.y
                        )
                    } else if wound.kind == .rawScratch {
                        // Bandage badge on healed scratch (matching ref_clinic_landscape.jpg)
                        Text("🩹")
                            .font(.system(size: 26))
                            .position(
                                x: 210 * wound.position.x,
                                y: 210 * wound.position.y
                            )
                            .transition(.scale)
                    }
                }
            }
            .frame(width: 210, height: 210)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                bounceAnimation = true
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
                .fill(Color.red.opacity(0.18))
                .frame(width: 44, height: 44)
                .scaleEffect(pulse ? 1.2 : 0.95)
            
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
