//
//  TreatmentRoomView.swift
//  AnimalHospital
//
//  Redesigned to match the reference app (Landscape with Bottom Tool Dock)
//

import SwiftUI

struct TreatmentRoomView: View {
    @ObservedObject var viewModel: HospitalViewModel
    let patient: AnimalPatient
    
    @StateObject private var engine: TreatmentEngine
    @State private var animalFrame: CGRect = .zero
    
    init(viewModel: HospitalViewModel, patient: AnimalPatient) {
        self.viewModel = viewModel
        self.patient = patient
        _engine = StateObject(wrappedValue: TreatmentEngine(patient: patient))
    }
    
    var body: some View {
        ZStack {
            // Soft Pastel Clinic Background
            LinearGradient(
                colors: [
                    Color(hex: "#E0F2F1"),
                    Color(hex: "#E1F5FE")
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 8) {
                // MARK: - Top Navigation Bar (Matching Image 3)
                HStack(spacing: 12) {
                    // Back Button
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
                    
                    // Grid Menu Button (Matching Image 3)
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
                    
                    // Patient Title
                    Text("Khám Bệnh: \(patient.type.displayName) 🩺")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#263238"))
                    
                    Spacer()
                    
                    // Health Progress Meter (Fixed width, clean layout without greedy GeometryReader)
                    HStack(spacing: 8) {
                        Text("❤️ Sức Khỏe:")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#E53935"))
                        
                        let total = Double(engine.patient.wounds.count)
                        let resolved = Double(engine.patient.wounds.filter { $0.isResolved }.count)
                        let ratio = total > 0 ? (resolved / total) : 0.0
                        
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(hex: "#CFD8DC"))
                                .frame(width: 140, height: 12)
                            
                            Capsule()
                                .fill(Color(hex: "#4CAF50"))
                                .frame(width: max(12, 140 * ratio), height: 12)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: ratio)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                    )
                    
                    // Star Counter
                    HStack(spacing: 5) {
                        Text("⭐")
                            .font(.system(size: 16))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.orange)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                    )
                    
                    // Sound Toggle Button
                    AudioToggleButton()
                }
                .padding(.horizontal, 24)
                .padding(.top, 6)
                
                // MARK: - Toddler Guide Hint Banner
                if let toolHint = engine.guideHintTool {
                    HStack(spacing: 6) {
                        Text("💡")
                            .font(.system(size: 14))
                        Text(toolHint.hintText)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#1A237E"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.yellow.opacity(0.35))
                    )
                    .transition(.opacity)
                }
                
                // MARK: - Center Patient Bed (Matching Image 3)
                ZStack {
                    // White Hospital Bed Card
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)
                    
                    // Procedural Animal Character with Interactive Wounds
                    AnimalCharacterView(
                        animalType: engine.patient.type,
                        isSad: !engine.allWoundsResolved,
                        isCelebrating: engine.allWoundsResolved,
                        wounds: engine.patient.wounds,
                        onTapWound: { idx in
                            engine.handleWoundTapped(index: idx)
                        }
                    )
                    .frame(width: 250, height: 250)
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
                    
                    // Sparkles effect upon curing
                    if engine.showSparkles {
                        Text("✨")
                            .font(.system(size: 48))
                            .offset(x: 30, y: -40)
                            .transition(.scale)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, 24)
                
                // MARK: - Bottom Tool Dock: Túi Bác Sĩ (Matching Image 3)
                HStack(spacing: 16) {
                    Text("Túi Bác Sĩ 🩺")
                        .font(.system(size: 13, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(hex: "#455A64"))
                        .padding(.leading, 8)
                    
                    // 5 Tools Laid Out Horizontally
                    ForEach(ToolType.allCases) { tool in
                        HorizontalToolItem(
                            tool: tool,
                            isSelected: engine.activeTool == tool,
                            isRecommended: engine.guideHintTool == tool,
                            isBeingDragged: engine.draggingTool == tool,
                            onDragChanged: { loc in
                                engine.handleToolDrag(
                                    tool: tool,
                                    location: loc,
                                    animalFrame: animalFrame
                                )
                            },
                            onDragEnded: {
                                engine.handleToolDragEnded()
                            },
                            onTap: {
                                engine.selectTool(tool)
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.white.opacity(0.96))
                        .shadow(color: Color.black.opacity(0.09), radius: 8, y: 3)
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 8)
            }
            
            // Pop-up Germ Squishing Minigame
            if engine.showGermPopup {
                GermLaserOverlay(
                    germsLeft: engine.popupGermsCount,
                    onPopGerm: { idx in
                        engine.popGermInMiniGame(at: idx)
                    },
                    onClose: {
                        engine.showGermPopup = false
                    }
                )
            }
            
            // Big Next Arrow Button on 100% cure (Matching video)
            if engine.allWoundsResolved {
                VStack {
                    Spacer()
                    Button(action: {
                        viewModel.completeTreatment(for: engine.patient)
                    }) {
                        HStack(spacing: 8) {
                            Text("Sang Chuồng Trại Chăm Sóc 🏡")
                            Text("➔")
                        }
                        .font(.system(size: 17, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 13)
                        .background(Capsule().fill(Color(hex: "#4CAF50")))
                        .shadow(color: Color(hex: "#4CAF50").opacity(0.4), radius: 10, y: 5)
                    }
                    .padding(.bottom, 22)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            
            // Floating Tool Drag Overlay (Rendered at top ZStack layer, NEVER gets clipped!)
            if let tool = engine.draggingTool {
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.45))
                        .frame(width: 88, height: 88)
                        .scaleEffect(1.2)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white, Color(hex: "#E0F7FA")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 74, height: 74)
                        .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 6)
                    
                    Text(tool.iconEmoji)
                        .font(.system(size: 40))
                }
                .position(x: engine.currentDragLocation.x, y: engine.currentDragLocation.y)
                .allowsHitTesting(false)
                .zIndex(999)
            }
        }
    }
}

// MARK: - Horizontal Tool Item (Matching Image 3 bottom tray)
struct HorizontalToolItem: View {
    let tool: ToolType
    let isSelected: Bool
    let isRecommended: Bool
    let isBeingDragged: Bool
    let onDragChanged: (CGPoint) -> Void
    let onDragEnded: () -> Void
    let onTap: () -> Void
    
    @State private var pulseAnimation: Bool = false
    
    var body: some View {
        VStack(spacing: 3) {
            ZStack {
                // Pulsing yellow halo if recommended
                if isRecommended {
                    Circle()
                        .stroke(Color.yellow, lineWidth: 3.5)
                        .frame(width: 58, height: 58)
                        .scaleEffect(pulseAnimation ? 1.15 : 0.95)
                        .opacity(pulseAnimation ? 0.9 : 0.4)
                }
                
                // Active green ring if selected
                if isSelected {
                    Circle()
                        .stroke(Color(hex: "#4CAF50"), lineWidth: 3)
                        .frame(width: 56, height: 56)
                }
                
                // Tool Circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isSelected ? [Color(hex: "#E8F5E9"), Color(hex: "#C8E6C9")] : [Color.white, Color(hex: "#F5F5F5")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .shadow(
                        color: isSelected ? Color.green.opacity(0.3) : Color.black.opacity(0.08),
                        radius: 4,
                        y: 2
                    )
                    .scaleEffect(isSelected ? 1.08 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
                
                Text(tool.iconEmoji)
                    .font(.system(size: 26))
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .opacity(isBeingDragged ? 0.35 : 1.0)
            }
            .gesture(
                DragGesture(coordinateSpace: .global)
                    .onChanged { value in
                        onDragChanged(value.location)
                    }
                    .onEnded { _ in
                        onDragEnded()
                    }
            )
            .simultaneousGesture(
                TapGesture().onEnded {
                    onTap()
                }
            )
            
            Text(tool.title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? Color(hex: "#2E7D32") : Color(hex: "#37474F"))
                .lineLimit(1)
        }
        .onAppear {
            if isRecommended {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulseAnimation = true
                }
            }
        }
    }
}
