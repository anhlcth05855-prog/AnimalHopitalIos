//
//  PaddockCareView.swift
//  AnimalHospital
//

import SwiftUI

struct PaddockCareView: View {
    @ObservedObject var viewModel: HospitalViewModel
    let patient: AnimalPatient
    
    @StateObject private var engine: PaddockCleanEngine
    @State private var animalOffsetX: CGFloat = 0
    @State private var animalEatingMunch: Bool = false
    
    init(viewModel: HospitalViewModel, patient: AnimalPatient) {
        self.viewModel = viewModel
        self.patient = patient
        _engine = StateObject(wrappedValue: PaddockCleanEngine(patient: patient))
    }
    
    var body: some View {
        ZStack {
            // Outdoor Paddock Background (Sky 40% + Grass 60%)
            VStack(spacing: 0) {
                // Sky
                Color(hex: "#B3E5FC")
                    .frame(height: 140)
                
                // Grass Meadow
                Color(hex: "#81C784")
                    .frame(maxHeight: .infinity)
            }
            .ignoresSafeArea()
            
            VStack(spacing: 8) {
                // Top Header (Back, Grid Menu, Title, Status Badges, Sound)
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 42, height: 42)
                                .shadow(color: Color.black.opacity(0.08), radius: 3, y: 2)
                            
                            Image(systemName: "arrow.backward")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(Color(hex: "#37474F"))
                        }
                    }
                    
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 42, height: 42)
                                .shadow(color: Color.black.opacity(0.08), radius: 3, y: 2)
                            
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.system(size: 16))
                                .foregroundColor(Color(hex: "#78909C"))
                        }
                    }
                    
                    Text("Chăm Sóc: \(patient.type.displayName) 🏡")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#263238"))
                    
                    Spacer()
                    
                    // Clean Status Badge
                    Text(engine.isPaddockFullyCleaned ? "Chuồng Sạch Bóng! ✨" : "🧹 Dọn chuồng: \(engine.trashPickedCount)/4")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#37474F"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.95)))
                        .shadow(color: Color.black.opacity(0.06), radius: 3)
                    
                    // Feed Status Badge
                    Text(engine.foodEatenCount >= 3 ? "Bé Đã No Nê! 😋" : "😋 Đang đói bụng")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#37474F"))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.white.opacity(0.95)))
                        .shadow(color: Color.black.opacity(0.06), radius: 3)
                    
                    AudioToggleButton()
                }
                .padding(.horizontal, 24)
                .padding(.top, 6)
                
                // Center Paddock Stage
                HStack(spacing: 16) {
                    ZStack {
                        // Wooden Fence in background
                        HStack(spacing: 24) {
                            ForEach(0..<8, id: \.self) { _ in
                                Rectangle()
                                    .fill(Color(hex: "#8D6E63"))
                                    .frame(width: 16, height: 75)
                                    .cornerRadius(3)
                            }
                        }
                        .offset(y: -40)
                        
                        // Mud patches / Dry leaves on ground (4 items)
                        if engine.trashPickedCount < 1 {
                            Button(action: { cleanMud(0) }) {
                                Text("🍂").font(.system(size: 38))
                            }
                            .offset(x: -120, y: 70)
                        }
                        
                        if engine.trashPickedCount < 2 {
                            Button(action: { cleanMud(1) }) {
                                Text("💩").font(.system(size: 32))
                            }
                            .offset(x: -40, y: 85)
                        }
                        
                        if engine.trashPickedCount < 3 {
                            Button(action: { cleanMud(2) }) {
                                Text("🍂").font(.system(size: 38))
                            }
                            .offset(x: 70, y: 75)
                        }
                        
                        if engine.trashPickedCount < 4 {
                            Button(action: { cleanMud(3) }) {
                                Text("🟤").font(.system(size: 34))
                            }
                            .offset(x: 130, y: 80)
                        }
                        
                        // Happy Chibi Procedural Animal in Center
                        ProceduralAnimalShapeView(
                            animalType: patient.type,
                            expression: .happy,
                            isChewing: animalEatingMunch,
                            isJumping: engine.isFullySatisfied
                        )
                        .frame(width: 240, height: 240)
                        .offset(x: animalOffsetX)
                        
                        // Thought Bubble for Food (Matching video)
                        if engine.foodEatenCount < 3 {
                            HStack(spacing: 6) {
                                Text("💭 Thèm:")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "#37474F"))
                                Text(patient.type.favoriteFoodEmoji)
                                    .font(.system(size: 24))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.white.opacity(0.95)))
                            .shadow(color: Color.black.opacity(0.08), radius: 4)
                            .offset(x: 90, y: -70)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // Right Shelf: Sponge Tool (Matching video)
                    VStack(spacing: 6) {
                        Button(action: {
                            cleanNextMud()
                        }) {
                            VStack(spacing: 4) {
                                Text("🧽")
                                    .font(.system(size: 36))
                                Text("Lau chuồng")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "#37474F"))
                            }
                            .frame(width: 86, height: 86)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.95))
                                    .shadow(color: Color.black.opacity(0.08), radius: 6)
                            )
                        }
                        .padding(.trailing, 24)
                    }
                }
                
                // Bottom Bar: 3 Food Plates (Matching video)
                HStack(spacing: 16) {
                    Text("Bữa Ăn Ngon 🥣:")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#33691E"))
                    
                    // Plate 1: Correct Favorite Food
                    FoodPlateView(
                        emoji: patient.type.favoriteFoodEmoji,
                        name: patient.type.favoriteFoodName,
                        isCorrect: true
                    ) {
                        feedAnimal(isCorrect: true)
                    }
                    
                    // Plate 2: Other Food 1
                    FoodPlateView(
                        emoji: "🍌",
                        name: "Chuối",
                        isCorrect: patient.type == .monkey
                    ) {
                        feedAnimal(isCorrect: patient.type == .monkey)
                    }
                    
                    // Plate 3: Other Food 2
                    FoodPlateView(
                        emoji: "🍉",
                        name: "Dưa hấu",
                        isCorrect: patient.type == .hippo
                    ) {
                        feedAnimal(isCorrect: patient.type == .hippo)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(hex: "#F0F4C3").opacity(0.95))
                        .shadow(color: Color.black.opacity(0.06), radius: 4)
                )
                .padding(.bottom, 8)
            }
            
            // Victory Finish Button (Matching video)
            if engine.isFullySatisfied {
                VStack {
                    Spacer()
                    Button(action: {
                        viewModel.completePaddockCare(for: patient)
                    }) {
                        Text("Thả Về Tự Nhiên & Khám Tiếp 🌿 🏠")
                            .font(.system(size: 17, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 13)
                            .background(Capsule().fill(Color(hex: "#4CAF50")))
                            .shadow(color: Color(hex: "#4CAF50").opacity(0.4), radius: 10, y: 5)
                    }
                    .padding(.bottom, 22)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
    }
    
    private func cleanMud(_ index: Int) {
        engine.sweepTrashItem(index: index)
        AudioManager.shared.playSound(.broomSweep)
        HapticFeedbackManager.shared.lightImpact()
    }
    
    private func cleanNextMud() {
        if engine.trashPickedCount < 4 {
            cleanMud(engine.trashPickedCount)
        }
    }
    
    private func feedAnimal(isCorrect: Bool) {
        if isCorrect {
            engine.feedFood(correctFood: true)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                animalEatingMunch = true
            }
            AudioManager.shared.playSound(.cheerCelebration)
            HapticFeedbackManager.shared.success()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                animalEatingMunch = false
            }
        } else {
            AudioManager.shared.playSound(.tap)
            HapticFeedbackManager.shared.selection()
            withAnimation(.easeInOut(duration: 0.1).repeatCount(4, autoreverses: true)) {
                animalOffsetX = 12
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                animalOffsetX = 0
            }
        }
    }
}

// MARK: - Food Plate Component
struct FoodPlateView: View {
    let emoji: String
    let name: String
    let isCorrect: Bool
    let onTap: () -> Void
    
    @State private var isBouncing: Bool = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                isBouncing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isBouncing = false
            }
            onTap()
        }) {
            HStack(spacing: 6) {
                Text(emoji)
                    .font(.system(size: 26))
                    .scaleEffect(isBouncing ? 1.25 : 1.0)
                
                Text(name)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#2E7D32"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.08), radius: 3, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
