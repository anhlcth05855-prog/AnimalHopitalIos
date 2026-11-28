//
//  NatureReleaseView.swift
//  AnimalHospital
//

import SwiftUI

struct NatureReleaseView: View {
    @ObservedObject var viewModel: HospitalViewModel
    let patient: AnimalPatient
    
    @State private var runAnimation: Bool = false
    @State private var showStarsReward: Bool = false
    
    var body: some View {
        ZStack {
            // Wild Nature Environment Background
            LinearGradient(
                colors: [
                    Color(red: 0.6, green: 0.88, blue: 0.95),
                    Color(red: 0.7, green: 0.92, blue: 0.65)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Celebration Title Banner
                VStack(spacing: 6) {
                    Text("🌿 RETURN TO NATURE 🌿")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundColor(.green)
                    
                    Text("\(patient.type.displayName) is fully recovered and returned to the \(patient.type.habitatName)!")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(.primary.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Animal running freely
                ZStack {
                    // Habitat elements (Trees / Grass)
                    HStack(spacing: 36) {
                        Text("🌲").font(.system(size: 60))
                        Text("🌴").font(.system(size: 70))
                        Text("🌿").font(.system(size: 50))
                        Text("🌳").font(.system(size: 65))
                    }
                    .offset(y: 40)
                    
                    // Cheerful jumping animal
                    Text(patient.type.iconEmoji)
                        .font(.system(size: 140))
                        .offset(x: runAnimation ? 70 : -70, y: runAnimation ? -40 : 10)
                        .rotationEffect(.degrees(runAnimation ? 12 : -12))
                        .shadow(color: Color.black.opacity(0.15), radius: 10, y: 8)
                }
                
                Spacer()
                
                // Reward Badge
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Text("⭐ +3 Star Reward for Little Doctor!")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.white))
                    .shadow(color: Color.orange.opacity(0.2), radius: 8, y: 4)
                    
                    Button(action: {
                        viewModel.releaseAnimalBackToNature(for: patient)
                    }) {
                        Text("Help Other Animal Friends 🏠")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 14)
                            .background(Capsule().fill(Color.green))
                            .shadow(color: Color.green.opacity(0.3), radius: 8, y: 4)
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                runAnimation = true
            }
            AudioManager.shared.playSound(.cheerCelebration)
            HapticFeedbackManager.shared.success()
        }
    }
}
