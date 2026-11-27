//
//  MainMenuView.swift
//  AnimalHospital
//
//  Matching Image 2 Reference
//

import SwiftUI

struct MainMenuView: View {
    @ObservedObject var viewModel: HospitalViewModel
    
    var body: some View {
        ZStack {
            // Soft meadow pastel background (Matching Image 2)
            LinearGradient(
                colors: [
                    Color(hex: "#E8F5E9"),
                    Color(hex: "#F1F8E9")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 8) {
                // MARK: - Top Navigation Bar (Matching Image 2)
                HStack(spacing: 12) {
                    // Hospital Logo / Title
                    HStack(spacing: 8) {
                        Text("🏥")
                            .font(.system(size: 26))
                        Text("Bệnh Viện Thú Nhỏ")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(hex: "#2E7D32"))
                    }
                    
                    Spacer()
                    
                    // Grid Menu Icon (Matching Image 2 top right)
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 40, height: 40)
                            .shadow(color: Color.black.opacity(0.08), radius: 3, y: 2)
                        
                        Image(systemName: "square.grid.2x2.fill")
                            .font(.system(size: 16))
                            .foregroundColor(Color(hex: "#78909C"))
                    }
                    
                    // Star Counter
                    HStack(spacing: 6) {
                        Text("⭐")
                            .font(.system(size: 18))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                    )
                    
                    // Audio Mute/Unmute
                    AudioToggleButton()
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                
                // Welcome Subtitle
                Text("Chọn Bé Thú Cần Chữa Trị 🐾")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#455A64"))
                
                // MARK: - Animal Patient Cards Carousel (Matching Image 2)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(viewModel.patients) { patient in
                            AnimalSelectionCard(patient: patient) {
                                viewModel.selectAnimal(patient)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 6)
                }
                
                Spacer(minLength: 4)
                
                // Toddler Safety & Offline Badge
                HStack(spacing: 6) {
                    Text("🛡️ Chơi Ngoại Tuyến (Offline 100%) • Tối ưu cho bé 2-3 tuổi")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(Color(hex: "#78909C"))
                }
                .padding(.bottom, 6)
            }
        }
    }
}

// MARK: - Animal Selection Card (Matching Image 2)
struct AnimalSelectionCard: View {
    let patient: AnimalPatient
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 6) {
                // Top Status Strip (Orange or Green)
                Rectangle()
                    .fill(patient.isReleased ? Color.green : Color.orange)
                    .frame(height: 5)
                    .cornerRadius(2.5)
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                
                // Status Badge
                HStack {
                    if patient.isReleased {
                        Text("Đã Khỏe Mạnh ✨")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.green.opacity(0.12)))
                    } else if patient.isTreated {
                        Text("Cần Chăm Sóc 🥣")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.orange.opacity(0.12)))
                    } else {
                        Text("Cần Cứu Chữa! 🆘")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.red.opacity(0.12)))
                    }
                    Spacer()
                }
                .padding(.horizontal, 12)
                
                // Chibi Procedural Animal Face (Matching Image 2)
                ProceduralAnimalShapeView(
                    animalType: patient.type,
                    expression: patient.isReleased ? .happy : .sad
                )
                .frame(width: 110, height: 110)
                
                // Animal Name
                Text(patient.type.displayName)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#263238"))
                
                // Favorite Food
                Text("\(patient.type.favoriteFoodEmoji) Thích: \(patient.type.favoriteFoodName)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(Color(hex: "#546E7A"))
                
                // Action Button
                Text(patient.isReleased ? "Khám lại 🩺" : "Chữa trị ngay")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(patient.isReleased ? Color.blue : Color.orange)
                    )
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
            }
            .frame(width: 180)
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, y: 3)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
