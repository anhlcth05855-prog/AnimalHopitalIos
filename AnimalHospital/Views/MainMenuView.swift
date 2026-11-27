//
//  MainMenuView.swift
//  AnimalHospital
//

import SwiftUI

struct MainMenuView: View {
    @ObservedObject var viewModel: HospitalViewModel
    
    var body: some View {
        ZStack {
            // Soft pleasant mint-cream meadow background matching reference
            LinearGradient(
                colors: [
                    Color(hex: "#F1F8E9"),
                    Color(hex: "#E8F5E9")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 8) {
                // Top Header Bar
                HStack(spacing: 12) {
                    // Logo + Title
                    HStack(spacing: 8) {
                        Text("🏥")
                            .font(.system(size: 26))
                        Text("Bệnh Viện Thú Nhỏ")
                            .font(.system(size: 21, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(hex: "#2E7D32"))
                    }
                    
                    Spacer()
                    
                    // Header Subtitle
                    Text("Chọn Bé Thú Cần Chữa Trị 🐾")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#546E7A"))
                    
                    Spacer()
                    
                    // Minimalist Star Counter & Sound
                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            Text("⭐")
                                .font(.system(size: 16))
                            Text("\(viewModel.starsCount)")
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#F57C00"))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color.white.opacity(0.9)))
                        .shadow(color: Color.black.opacity(0.05), radius: 3)
                        
                        AudioToggleButton()
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 10)
                
                Spacer(minLength: 4)
                
                // Horizontal Carousel of Animal Selection Cards (Matching reference screenshot)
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
                
                Spacer(minLength: 4)
                
                // Bottom Offline & Safety Badge
                HStack(spacing: 6) {
                    Text("🛡️ Chơi Ngoại Tuyến (Offline 100%) • Tối ưu cho bé 2–3 tuổi")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(Color(hex: "#78909C"))
                }
                .padding(.bottom, 6)
            }
        }
    }
}

// MARK: - Animal Selection Card (Matching ref_menu_landscape.jpg)
struct AnimalSelectionCard: View {
    let patient: AnimalPatient
    let onSelect: () -> Void
    
    @State private var isPressed: Bool = false
    
    var body: some View {
        Button(action: onSelect) {
            ZStack(alignment: .topLeading) {
                // Background Card
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
                
                // Grid Menu Icon in top-left corner (matching reference screenshot)
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Color(hex: "#CFD8DC"))
                    .padding(14)
                
                VStack(spacing: 6) {
                    Spacer(minLength: 16)
                    
                    // Cute Chibi Procedural Animal
                    ProceduralAnimalShapeView(
                        animalType: patient.type,
                        expression: patient.isReleased ? .happy : .sad
                    )
                    .frame(width: 135, height: 135)
                    
                    // Animal Name
                    Text(patient.type.displayName)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#37474F"))
                    
                    // Orange Bottom Accent Bar (matching reference screenshot)
                    Capsule()
                        .fill(patient.isReleased ? Color(hex: "#4CAF50") : Color(hex: "#FF7043"))
                        .frame(width: 110, height: 5)
                        .padding(.top, 2)
                        .padding(.bottom, 12)
                }
                .frame(maxWidth: .infinity)
            }
            .frame(width: 195, height: 235)
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(CardPressButtonStyle(isPressed: $isPressed))
    }
}

struct CardPressButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { newValue in
                withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                    isPressed = newValue
                }
            }
    }
}
