//
//  PaddockCareView.swift
//  AnimalHospital
//

import SwiftUI

struct PaddockCareView: View {
    @ObservedObject var viewModel: HospitalViewModel
    let patient: AnimalPatient
    
    @StateObject private var engine: PaddockCleanEngine
    
    init(viewModel: HospitalViewModel, patient: AnimalPatient) {
        self.viewModel = viewModel
        self.patient = patient
        _engine = StateObject(wrappedValue: PaddockCleanEngine(patient: patient))
    }
    
    var body: some View {
        ZStack {
            // Outdoor Paddock Background (Green lawn + sunny sky)
            VStack(spacing: 0) {
                // Sky
                LinearGradient(
                    colors: [Color.blue.opacity(0.3), Color.cyan.opacity(0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 240)
                
                // Grass Meadow Ground
                LinearGradient(
                    colors: [Color(red: 0.55, green: 0.82, blue: 0.45), Color(red: 0.45, green: 0.75, blue: 0.35)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .ignoresSafeArea()
            
            VStack(spacing: 12) {
                // Header (Back button, Title, Stars)
                HStack {
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        Image(systemName: "arrow.backward.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.white)
                            .shadow(radius: 2)
                    }
                    
                    Spacer()
                    
                    Text("🏡 Chăm Sóc & Vệ Sinh Chuồng")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.black.opacity(0.2)))
                    
                    Spacer()
                    
                    AudioToggleButton()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Instructions / Goal status
                HStack(spacing: 16) {
                    StatusBadge(
                        title: "Dọn dẹp",
                        isCompleted: engine.isPaddockFullyCleaned,
                        icon: "🧹"
                    )
                    
                    StatusBadge(
                        title: "Bữa ăn (\(engine.foodEatenCount)/3)",
                        isCompleted: engine.foodEatenCount >= 3,
                        icon: patient.type.favoriteFoodEmoji
                    )
                }
                
                Spacer()
                
                // Center Interactive Paddock Yard
                ZStack {
                    // Paddock Fence in background
                    HStack(spacing: 16) {
                        ForEach(0..<6) { _ in
                            Rectangle()
                                .fill(Color.brown.opacity(0.85))
                                .frame(width: 14, height: 90)
                                .cornerRadius(4)
                        }
                    }
                    .offset(y: -40)
                    .opacity(engine.fenceScrubProgress >= 1.0 ? 1.0 : 0.6)
                    
                    // Fence Dirt spots (Tap sponge to clean)
                    if engine.fenceScrubProgress < 1.0 {
                        Button(action: {
                            engine.scrubFence()
                        }) {
                            Text("🧽 Chạm để lau sạch!")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .padding(8)
                                .background(Capsule().fill(Color.brown))
                        }
                        .offset(x: 80, y: -50)
                    }
                    
                    // Animal Character in Paddock
                    AnimalCharacterView(
                        animalType: patient.type,
                        isSad: false,
                        isEating: engine.isAnimalHappyEating,
                        isCelebrating: engine.isFullySatisfied
                    )
                    
                    // Mud puddle on ground
                    if engine.mudCleanProgress < 1.0 {
                        Button(action: {
                            engine.sprayWaterOnMud()
                        }) {
                            ZStack {
                                Ellipse()
                                    .fill(Color(red: 0.5, green: 0.35, blue: 0.2).opacity(1.0 - engine.mudCleanProgress * 0.8))
                                    .frame(width: 120, height: 50)
                                
                                Text("🚿 Xịt nước")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }
                        .offset(x: -80, y: 110)
                    }
                    
                    // Trash debris on ground (Leaves / Branches)
                    if engine.trashPickedCount < 3 {
                        HStack(spacing: 24) {
                            ForEach(0..<(3 - engine.trashPickedCount), id: \.self) { idx in
                                Button(action: {
                                    engine.sweepTrashItem(index: idx)
                                }) {
                                    Text("🍂")
                                        .font(.system(size: 32))
                                        .shadow(radius: 2)
                                }
                            }
                        }
                        .offset(x: 70, y: 115)
                    }
                }
                .frame(width: 330, height: 290)
                
                Spacer()
                
                // Bottom Care Tool Bar & Food Bowl
                VStack(spacing: 8) {
                    HStack(spacing: 20) {
                        // Clean Tools
                        ForEach(CleanTool.allCases) { tool in
                            Button(action: {
                                engine.selectTool(tool)
                            }) {
                                VStack(spacing: 4) {
                                    ZStack {
                                        Circle()
                                            .fill(engine.selectedTool == tool ? Color.blue.opacity(0.2) : Color.white)
                                            .frame(width: 64, height: 64)
                                            .shadow(color: Color.black.opacity(0.1), radius: 4)
                                        
                                        if tool == .foodBowl {
                                            Text(patient.type.favoriteFoodEmoji)
                                                .font(.system(size: 34))
                                        } else {
                                            Text(tool.iconEmoji)
                                                .font(.system(size: 34))
                                        }
                                    }
                                    
                                    Text(tool == .foodBowl ? patient.type.favoriteFoodName : tool.title)
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    // Quick Action: Tap to feed if food bowl selected
                    if engine.selectedTool == .foodBowl && engine.foodEatenCount < 3 {
                        Button(action: {
                            engine.feedBite()
                        }) {
                            HStack {
                                Text(patient.type.favoriteFoodEmoji)
                                    .font(.system(size: 24))
                                Text("Cho Bé Ăn \(patient.type.favoriteFoodName) 😋")
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 24)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(Color.orange))
                            .shadow(color: Color.orange.opacity(0.3), radius: 6, y: 3)
                        }
                        .padding(.top, 4)
                    }
                }
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white.opacity(0.95))
                        .shadow(color: Color.black.opacity(0.1), radius: 8, y: -2)
                )
            }
            
            // Celebration overlay upon complete clean and feeding
            if engine.showCleanCelebration {
                ConfettiCelebrationView(
                    message: "Chuồng trại sạch bóng và \(patient.type.displayName) đã no nê! Chuẩn bị về với thiên nhiên nhé!"
                )
            }
        }
        .onAppear {
            engine.onPaddockCareCompleted = { finishedPatient in
                viewModel.completePaddockCare(for: finishedPatient)
            }
        }
    }
}

struct StatusBadge: View {
    let title: String
    let isCompleted: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 6) {
            Text(icon)
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
            if isCompleted {
                Text("✓")
                    .foregroundColor(.green)
                    .fontWeight(.black)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.white.opacity(0.9)))
        .shadow(color: Color.black.opacity(0.06), radius: 4)
    }
}

