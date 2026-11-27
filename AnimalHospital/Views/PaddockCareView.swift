//
//  PaddockCareView.swift
//  AnimalHospital
//
//  Redesigned with super intuitive cleaning (Tap & Drag Sponge) & feeding (Tap & Drag All Foods)
//

import SwiftUI

struct PaddockCareView: View {
    @ObservedObject var viewModel: HospitalViewModel
    let patient: AnimalPatient
    
    @StateObject private var engine: PaddockCleanEngine
    @State private var dirtFrames: [Int: CGRect] = [:]
    @State private var animalFrame: CGRect = .zero
    @State private var flyingFoodPosition: CGPoint = .zero
    @State private var showFlyingFood: Bool = false
    
    init(viewModel: HospitalViewModel, patient: AnimalPatient) {
        self.viewModel = viewModel
        self.patient = patient
        _engine = StateObject(wrappedValue: PaddockCleanEngine(patient: patient))
    }
    
    var body: some View {
        ZStack {
            // Outdoor Paddock Background (Sky 40% + Grass Meadow 60%)
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Color(hex: "#81D4FA"), Color(hex: "#B3E5FC")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 140)
                
                LinearGradient(
                    colors: [Color(hex: "#81C784"), Color(hex: "#66BB6A")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(maxHeight: .infinity)
            }
            .ignoresSafeArea()
            
            VStack(spacing: 6) {
                // MARK: - Top Navigation Bar
                HStack(spacing: 12) {
                    // Back Button
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 38, height: 38)
                                .shadow(color: Color.black.opacity(0.08), radius: 3, y: 1)
                            
                            Image(systemName: "arrow.backward")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color(hex: "#37474F"))
                        }
                    }
                    
                    // Grid Menu Button
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 38, height: 38)
                                .shadow(color: Color.black.opacity(0.08), radius: 3, y: 1)
                            
                            Image(systemName: "square.grid.2x2.fill")
                                .font(.system(size: 15))
                                .foregroundColor(Color(hex: "#78909C"))
                        }
                    }
                    
                    // Title
                    Text("Chăm Sóc: \(patient.type.displayName) 🏡")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#263238"))
                    
                    Spacer()
                    
                    // Clean Status Badge
                    HStack(spacing: 6) {
                        Text(engine.isPaddockFullyCleaned ? "✨ Chuồng Sạch Bóng! ✅" : "🧹 Dọn chuồng: \(engine.trashPickedCount)/4")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(engine.isPaddockFullyCleaned ? Color(hex: "#1B5E20") : Color(hex: "#37474F"))
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(
                        Capsule()
                            .fill(engine.isPaddockFullyCleaned ? Color(hex: "#C8E6C9") : Color.white.opacity(0.95))
                            .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
                    )
                    
                    // Feed Status Badge
                    HStack(spacing: 6) {
                        Text(engine.foodEatenCount >= 3 ? "😋 Bé Đã No Nê! ✅" : "🥣 Cho ăn: \(engine.foodEatenCount)/3")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(engine.foodEatenCount >= 3 ? Color(hex: "#1B5E20") : Color(hex: "#37474F"))
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(
                        Capsule()
                            .fill(engine.foodEatenCount >= 3 ? Color(hex: "#C8E6C9") : Color.white.opacity(0.95))
                            .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
                    )
                    
                    // Sound Toggle
                    AudioToggleButton()
                }
                .frame(height: 42)
                .padding(.horizontal, 20)
                .padding(.top, 4)
                
                // MARK: - Center Paddock Stage
                HStack(spacing: 12) {
                    ZStack {
                        // Wooden Fence in background
                        HStack(spacing: 22) {
                            ForEach(0..<9, id: \.self) { _ in
                                Rectangle()
                                    .fill(Color(hex: "#8D6E63"))
                                    .frame(width: 14, height: 70)
                                    .cornerRadius(3)
                            }
                        }
                        .offset(y: -40)
                        
                        // Animal Character (allowsHitTesting = false so it NEVER blocks ground touches!)
                        ProceduralAnimalShapeView(
                            animalType: patient.type,
                            expression: .happy,
                            isChewing: engine.isAnimalHappyEating,
                            isJumping: engine.isFullySatisfied
                        )
                        .frame(width: 220, height: 220)
                        .background(
                            GeometryReader { proxy in
                                Color.clear
                                    .onAppear {
                                        animalFrame = proxy.frame(in: .global)
                                    }
                                    .onChange(of: proxy.frame(in: .global)) { newFrame in
                                        animalFrame = newFrame
                                    }
                            }
                        )
                        .allowsHitTesting(false)
                        .zIndex(5)
                        
                        // Floating hearts / munch effects when eating
                        if engine.isAnimalHappyEating {
                            HStack(spacing: 12) {
                                Text("❤️").font(.system(size: 28))
                                Text("✨").font(.system(size: 32))
                                Text("😋").font(.system(size: 28))
                            }
                            .offset(y: -100)
                            .transition(.scale.combined(with: .opacity))
                            .zIndex(15)
                        }
                        
                        // Thought Bubble for Favorite Food
                        if engine.foodEatenCount < 3 {
                            HStack(spacing: 5) {
                                Text("💭")
                                    .font(.system(size: 14))
                                Text("Thèm:")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(Color(hex: "#37474F"))
                                Text(patient.type.favoriteFoodEmoji)
                                    .font(.system(size: 20))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.white.opacity(0.95)))
                            .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
                            .offset(x: 80, y: -70)
                            .zIndex(10)
                        }
                        
                        // 4 Dirt / Trash Items on the Paddock Ground (Interactive & Tap-friendly)
                        ForEach(engine.dirtItems) { item in
                            if !item.isCleaned {
                                Button(action: {
                                    engine.cleanDirtItem(byId: item.id)
                                }) {
                                    ZStack {
                                        // Soft highlight circle
                                        Circle()
                                            .fill(Color.white.opacity(0.35))
                                            .frame(width: 48, height: 48)
                                        
                                        Text(item.emoji)
                                            .font(.system(size: 34))
                                    }
                                    .frame(width: 60, height: 60)
                                    .contentShape(Rectangle())
                                }
                                .offset(x: item.xOffset, y: item.yOffset)
                                .background(
                                    GeometryReader { proxy in
                                        Color.clear
                                            .onAppear {
                                                dirtFrames[item.id] = proxy.frame(in: .global)
                                            }
                                            .onChange(of: proxy.frame(in: .global)) { newFrame in
                                                dirtFrames[item.id] = newFrame
                                            }
                                    }
                                )
                                .transition(.scale)
                                .zIndex(20)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // MARK: - Right Shelf: Sponge Tool 🧽 (Tap or Drag to Clean)
                    VStack(spacing: 4) {
                        Text("Dụng Cụ 🧽")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(hex: "#455A64"))
                            .padding(.top, 6)
                        
                        VStack(spacing: 6) {
                            // Draggable Sponge Button
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(hex: "#FFF9C4"), Color(hex: "#FFF176")],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .frame(width: 58, height: 58)
                                    .shadow(color: Color.black.opacity(0.1), radius: 4, y: 2)
                                
                                Text("🧽")
                                    .font(.system(size: 32))
                                    .opacity(engine.isDraggingSponge ? 0.3 : 1.0)
                            }
                            .contentShape(Circle())
                            .gesture(
                                DragGesture(coordinateSpace: .global)
                                    .onChanged { value in
                                        engine.isDraggingSponge = true
                                        engine.spongeLocation = value.location
                                        engine.checkSpongeCollision(at: value.location, dirtFrames: dirtFrames)
                                    }
                                    .onEnded { _ in
                                        engine.isDraggingSponge = false
                                    }
                            )
                            .simultaneousGesture(
                                TapGesture().onEnded {
                                    engine.cleanNextDirtItem()
                                }
                            )
                            
                            Text("Chạm hoặc Kéo để lau")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#5D4037"))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 4)
                        }
                        .padding(.vertical, 6)
                        
                        Spacer()
                    }
                    .frame(width: 82)
                    .frame(maxHeight: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 22)
                            .fill(Color.white.opacity(0.96))
                            .shadow(color: Color.black.opacity(0.08), radius: 6, y: 2)
                    )
                }
                .padding(.horizontal, 20)
                
                // MARK: - Bottom Bar: 3 Food Plates (Tap OR Drag to Feed)
                HStack(spacing: 14) {
                    Text("Bữa Ăn Ngon 🥣:")
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#33691E"))
                    
                    // Plate 1: Favorite Food (Guaranteed Delicious)
                    InteractiveFoodPlate(
                        emoji: patient.type.favoriteFoodEmoji,
                        name: patient.type.favoriteFoodName,
                        badge: "⭐ Thích nhất!",
                        isFavorite: true,
                        onTap: {
                            feedAnimal(emoji: patient.type.favoriteFoodEmoji, isFavorite: true)
                        },
                        onDragChanged: { loc in
                            engine.draggingFoodEmoji = patient.type.favoriteFoodEmoji
                            engine.draggingFoodName = patient.type.favoriteFoodName
                            engine.foodDragLocation = loc
                        },
                        onDragEnded: { loc in
                            handleFoodDropped(at: loc, emoji: patient.type.favoriteFoodEmoji, isFavorite: true)
                            engine.draggingFoodEmoji = nil
                        }
                    )
                    
                    // Plate 2: Fresh Milk (Delicious for all animals)
                    InteractiveFoodPlate(
                        emoji: "🥛",
                        name: "Sữa ấm thơm",
                        badge: "Ngon tuyệt",
                        isFavorite: false,
                        onTap: {
                            feedAnimal(emoji: "🥛", isFavorite: false)
                        },
                        onDragChanged: { loc in
                            engine.draggingFoodEmoji = "🥛"
                            engine.draggingFoodName = "Sữa tươi"
                            engine.foodDragLocation = loc
                        },
                        onDragEnded: { loc in
                            handleFoodDropped(at: loc, emoji: "🥛", isFavorite: false)
                            engine.draggingFoodEmoji = nil
                        }
                    )
                    
                    // Plate 3: Sweet Apple (Delicious fruit treat)
                    InteractiveFoodPlate(
                        emoji: "🍎",
                        name: "Táo ngọt giòn",
                        badge: "Thanh mát",
                        isFavorite: false,
                        onTap: {
                            feedAnimal(emoji: "🍎", isFavorite: false)
                        },
                        onDragChanged: { loc in
                            engine.draggingFoodEmoji = "🍎"
                            engine.draggingFoodName = "Táo ngọt"
                            engine.foodDragLocation = loc
                        },
                        onDragEnded: { loc in
                            handleFoodDropped(at: loc, emoji: "🍎", isFavorite: false)
                            engine.draggingFoodEmoji = nil
                        }
                    )
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(hex: "#F9FBE7").opacity(0.98))
                        .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 6)
            }
            
            // Floating Sponge Overlay when Dragging
            if engine.isDraggingSponge {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.25))
                        .frame(width: 80, height: 80)
                    
                    Text("🧽")
                        .font(.system(size: 46))
                    
                    Text("🫧")
                        .font(.system(size: 24))
                        .offset(x: 20, y: -20)
                }
                .position(engine.spongeLocation)
                .allowsHitTesting(false)
                .zIndex(999)
            }
            
            // Floating Food Overlay when Dragging Food to Animal's Mouth
            if let emoji = engine.draggingFoodEmoji {
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.45))
                        .frame(width: 78, height: 78)
                        .scaleEffect(1.2)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 64, height: 64)
                        .shadow(color: Color.black.opacity(0.25), radius: 8, y: 4)
                    
                    Text(emoji)
                        .font(.system(size: 36))
                }
                .position(engine.foodDragLocation)
                .allowsHitTesting(false)
                .zIndex(999)
            }
            
            // Victory Button when both Cleaning & Feeding are 100% complete
            if engine.isFullySatisfied {
                VStack {
                    Spacer()
                    Button(action: {
                        viewModel.completePaddockCare(for: patient)
                    }) {
                        HStack(spacing: 8) {
                            Text("Bé Đã Khỏe Mạnh! Thả Về Tự Nhiên 🌿")
                            Text("➔")
                        }
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(hex: "#4CAF50")))
                        .shadow(color: Color(hex: "#4CAF50").opacity(0.45), radius: 10, y: 4)
                    }
                    .padding(.bottom, 16)
                    .transition(.scale.combined(with: .opacity))
                }
                .zIndex(100)
            }
        }
    }
    
    // MARK: - Actions
    
    private func feedAnimal(emoji: String, isFavorite: Bool) {
        guard engine.foodEatenCount < 3 else { return }
        engine.feedBite(foodEmoji: emoji, isFavorite: isFavorite)
        if isFavorite {
            viewModel.starsCount += 1
        }
    }
    
    private func handleFoodDropped(at location: CGPoint, emoji: String, isFavorite: Bool) {
        // Feed if dropped near animal (generous radius of 150pt) or anywhere in center
        let isNearAnimal = animalFrame != .zero && animalFrame.insetBy(dx: -50, dy: -50).contains(location)
        if isNearAnimal || location.y < 300 {
            feedAnimal(emoji: emoji, isFavorite: isFavorite)
        }
    }
}

// MARK: - Interactive Food Plate Component (Supports both Tap & Drag)
struct InteractiveFoodPlate: View {
    let emoji: String
    let name: String
    let badge: String
    let isFavorite: Bool
    let onTap: () -> Void
    let onDragChanged: (CGPoint) -> Void
    let onDragEnded: (CGPoint) -> Void
    
    @State private var isPressing: Bool = false
    
    var body: some View {
        HStack(spacing: 6) {
            Text(emoji)
                .font(.system(size: 26))
                .scaleEffect(isPressing ? 1.25 : 1.0)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "#2E7D32"))
                
                Text(badge)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundColor(isFavorite ? Color.orange : Color(hex: "#689F38"))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
        )
        .contentShape(Rectangle())
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    onDragChanged(value.location)
                }
                .onEnded { value in
                    onDragEnded(value.location)
                }
        )
        .simultaneousGesture(
            TapGesture().onEnded {
                withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                    isPressing = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    isPressing = false
                }
                onTap()
            }
        )
    }
}
