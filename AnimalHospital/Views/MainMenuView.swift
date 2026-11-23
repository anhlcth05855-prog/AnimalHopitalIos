//
//  MainMenuView.swift
//  AnimalHospital
//

import SwiftUI

struct MainMenuView: View {
    @ObservedObject var viewModel: HospitalViewModel
    
    var body: some View {
        ZStack {
            // Cheerful pastel jungle/meadow background
            LinearGradient(
                colors: [
                    Color(red: 0.85, green: 0.95, blue: 0.88),
                    Color(red: 0.90, green: 0.96, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Top Navigation & Stats Bar
                HStack {
                    // Hospital Logo / Title
                    HStack(spacing: 8) {
                        Text("🏥")
                            .font(.system(size: 32))
                        Text("Bệnh Viện Thú Nhỏ")
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.green.opacity(0.85))
                    }
                    
                    Spacer()
                    
                    // Star Counter
                    HStack(spacing: 6) {
                        Text("⭐")
                            .font(.system(size: 24))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.9)))
                    .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                    
                    // Audio Mute/Unmute
                    AudioToggleButton()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Welcome Subtitle
                Text("Chọn một người bạn nhỏ cần giúp đỡ nhé! 🐾")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(Color.secondary)
                
                // Animal Patient Cards Carousel / Grid
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(viewModel.patients) { patient in
                            AnimalSelectionCard(patient: patient) {
                                viewModel.selectAnimal(patient)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                }
                
                Spacer()
                
                // Offline Notice / Toddler Safety Badge
                HStack(spacing: 8) {
                    Text("🛡️ Chơi Ngoại Tuyến (Offline) • Thân thiện cho bé 2-5 tuổi")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(Color.gray)
                }
                .padding(.bottom, 12)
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
            VStack(spacing: 12) {
                // Status Badge
                HStack {
                    if patient.isReleased {
                        Text("Đã Khỏe Mạnh ✨")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.green.opacity(0.15)))
                    } else if patient.isTreated {
                        Text("Cần Chăm Sóc 🥣")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.orange.opacity(0.15)))
                    } else {
                        Text("Cần Cứu Chữa! 🆘")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.red.opacity(0.15)))
                    }
                    Spacer()
                }
                
                // Animal Portrait
                ZStack {
                    Circle()
                        .fill(patient.type.primaryColor.opacity(0.2))
                        .frame(width: 130, height: 130)
                    
                    Text(patient.type.iconEmoji)
                        .font(.system(size: 85))
                        .scaleEffect(isHovering ? 1.08 : 1.0)
                }
                
                // Animal Name
                Text(patient.type.displayName)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                
                // Action Button Indicator
                Text(patient.isReleased ? "Khám lại" : "Chữa trị ngay")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(patient.isReleased ? Color.blue : Color.orange)
                    )
                    .shadow(color: Color.orange.opacity(0.3), radius: 6, x: 0, y: 3)
            }
            .padding(18)
            .frame(width: 210, height: 320)
            .background(
                RoundedRectangle(cornerRadius: 26)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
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

