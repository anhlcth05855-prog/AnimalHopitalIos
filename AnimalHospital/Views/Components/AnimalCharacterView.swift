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
                .fill(Color.black.opacity(0.12))
                .frame(width: 260, height: 36)
                .offset(y: 130)
                .scaleEffect(bounceAnimation ? 1.05 : 0.95)
            
            // Procedural Vector Chibi Animal (Matching the video)
            ZStack {
                ProceduralAnimalShapeView(
                    animalType: animalType,
                    expression: isSad ? .sad : .happy,
                    isChewing: isEating,
                    isJumping: isCelebrating
                )
                .frame(width: 250, height: 250)
                
                // Render Active Wounds directly on character body
                ForEach(0..<wounds.count, id: \.self) { index in
                    let wound = wounds[index]
                    if !wound.isResolved {
                        Button(action: {
                            onTapWound?(index)
                        }) {
                            WoundBadgeView(wound: wound)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .position(
                            x: 250 * wound.position.x,
                            y: 250 * wound.position.y
                        )
                    } else if wound.kind == .rawScratch {
                        // Bandage badge on healed scratch
                        Text("🩹")
                            .font(.system(size: 28))
                            .position(
                                x: 250 * wound.position.x,
                                y: 250 * wound.position.y
                            )
                            .transition(.scale)
                    }
                }
            }
            .frame(width: 250, height: 250)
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
                .fill(Color.red.opacity(0.25))
                .frame(width: 48, height: 48)
                .scaleEffect(pulse ? 1.25 : 0.95)
            
            Text(wound.iconEmoji)
                .font(.system(size: 30))
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
