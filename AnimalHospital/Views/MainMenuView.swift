//
//  MainMenuView.swift
//  AnimalHospital
//

import SwiftUI

struct MainMenuView: View {
    @ObservedObject var viewModel: HospitalViewModel
    
    var body: some View {
        ZStack {
            // Cheerful pastel medical/meadow background
            LinearGradient(
                colors: [
                    Color(red: 0.88, green: 0.96, blue: 0.90),
                    Color(red: 0.92, green: 0.97, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 12) {
                // Top Navigation & Stats Bar
                HStack(spacing: 12) {
                    // Hospital Logo / Title
                    HStack(spacing: 8) {
                        Text("🏥")
                            .font(.system(size: 28))
                        Text("Bệnh Viện Thú Nhỏ")
                            .font(.system(size: 22, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(hex: "#2E7D32"))
                    }
                    
                    Spacer()
                    
                    // Star Counter
                    HStack(spacing: 6) {
                        Text("⭐")
                            .font(.system(size: 20))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.95)))
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                    
                    // Audio Mute/Unmute
                    AudioToggleButton()
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                
                // Welcome Subtitle
                Text("Chọn Bé Thú Cần Chữa Trị 🐾")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#455A64"))
                
                // Animal Patient Cards Carousel
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 18) {
                        ForEach(viewModel.patients) { patient in
                            AnimalSelectionCard(patient: patient) {
                                viewModel.selectAnimal(patient)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
                }
                
                Spacer()
                
                // Offline Notice / Toddler Safety Badge
                HStack(spacing: 6) {
                    Text("🛡️ Chơi Ngoại Tuyến (Offline 100%) • Tối ưu cho bé 2-3 tuổi")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(Color(hex: "#78909C"))
                }
                .padding(.bottom, 8)
            }
        }
    }
}

struct AnimalSelectionCard: View {
    let patient: AnimalPatient
    let onSelect: () -> Void
    
    @State private var isHovering: Bool = false
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 8) {
                // Top Status Strip (Orange or Green)
                Rectangle()
                    .fill(patient.isReleased ? Color.green : Color.orange)
                    .frame(height: 6)
                    .cornerRadius(3)
                    .padding(.horizontal, 14)
                    .padding(.top, 8)
                
                // Status Badge
                HStack {
                    if patient.isReleased {
                        Text("Đã Khỏe Mạnh ✨")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.green.opacity(0.12)))
                    } else if patient.isTreated {
                        Text("Cần Chăm Sóc 🥣")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.orange.opacity(0.12)))
                    } else {
                        Text("Cần Cứu Chữa! 🆘")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(Color.red.opacity(0.12)))
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                
                // Chibi Procedural Animal Face (Matching the video)
                ProceduralAnimalShapeView(
                    animalType: patient.type,
                    expression: patient.isReleased ? .happy : .sad
                )
                .frame(width: 130, height: 130)
                .scaleEffect(isHovering ? 1.05 : 0.98)
                
                // Animal Name
                Text(patient.type.displayName)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#263238"))
                
                // Favorite Food
                Text("\(patient.type.favoriteFoodEmoji) Thích: \(patient.type.favoriteFoodName)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(Color(hex: "#546E7A"))
                
                // Action Button
                Text(patient.isReleased ? "Khám lại 🩺" : "Chữa trị ngay")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        Capsule()
                            .fill(patient.isReleased ? Color.blue : Color.orange)
                    )
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
            }
            .frame(width: 200, height: 290)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isHovering = true
            }
        }
    }
}
