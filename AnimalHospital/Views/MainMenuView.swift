//
//  MainMenuView.swift
//  AnimalHospital
//
//  Matching Image 2 Reference (English UI)
//

import SwiftUI

struct MainMenuView: View {
    @ObservedObject var viewModel: HospitalViewModel
    
    var body: some View {
        ZStack {
            // Soft meadow pastel background
            LinearGradient(
                colors: [
                    Color(hex: "#E8F5E9"),
                    Color(hex: "#F1F8E9")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 6) {
                // MARK: - Top Navigation Bar
                HStack(spacing: 12) {
                    // Hospital Logo / Title
                    HStack(spacing: 8) {
                        Text("🏥")
                            .font(.system(size: 24))
                        Text("Animal Hospital")
                            .font(.system(size: 20, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(hex: "#2E7D32"))
                    }
                    
                    Spacer()
                    
                    // Grid Menu Icon
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 38, height: 38)
                            .shadow(color: Color.black.opacity(0.08), radius: 3, y: 1)
                        
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "#78909C"))
                    }
                    
                    // Star Counter
                    HStack(spacing: 5) {
                        Text("⭐")
                            .font(.system(size: 16))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
                    )
                    
                    // Audio Mute/Unmute
                    AudioToggleButton()
                }
                .padding(.horizontal, 24)
                .padding(.top, 6)
                
                // Welcome Subtitle
                Text("Choose a Little Patient to Heal 🐾")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#455A64"))
                
                // MARK: - Animal Patient Cards Carousel
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(viewModel.patients) { patient in
                            AnimalSelectionCard(patient: patient) {
                                viewModel.selectAnimal(patient)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 4)
                }
                
                Spacer(minLength: 2)
                
                // Toddler Safety & Offline Badge
                HStack(spacing: 6) {
                    Text("🛡️ 100% Offline Play • Perfect for Toddlers (Ages 2-3)")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: "#78909C"))
                }
                .padding(.bottom, 4)
            }
        }
    }
}

// MARK: - Animal Selection Card
struct AnimalSelectionCard: View {
    let patient: AnimalPatient
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 4) {
                // Top Status Strip
                Rectangle()
                    .fill(patient.isReleased ? Color.green : Color.orange)
                    .frame(height: 4)
                    .cornerRadius(2)
                    .padding(.horizontal, 12)
                    .padding(.top, 6)
                
                // Status Badge
                HStack {
                    if patient.isReleased {
                        Text("Healthy & Happy ✨")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.green.opacity(0.12)))
                    } else if patient.isTreated {
                        Text("Needs Paddock Care 🥣")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.orange.opacity(0.12)))
                    } else {
                        Text("Needs Healing! 🆘")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color.red.opacity(0.12)))
                    }
                    Spacer()
                }
                .padding(.horizontal, 10)
                
                // Chibi Procedural Animal Face
                ProceduralAnimalShapeView(
                    animalType: patient.type,
                    expression: patient.isReleased ? .happy : .sad
                )
                .frame(width: 95, height: 95)
                
                // Animal Name
                Text(patient.type.displayName)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#263238"))
                
                // Favorite Food
                Text("\(patient.type.favoriteFoodEmoji) Loves: \(patient.type.favoriteFoodName)")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundColor(Color(hex: "#546E7A"))
                
                // Action Button
                Text(patient.isReleased ? "Checkup Again 🩺" : "Heal Now ➔")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(patient.isReleased ? Color.blue : Color.orange)
                    )
                    .padding(.horizontal, 10)
                    .padding(.bottom, 6)
            }
            .frame(width: 165)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 6, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
