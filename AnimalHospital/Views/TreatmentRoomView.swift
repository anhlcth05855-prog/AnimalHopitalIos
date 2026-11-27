//
//  TreatmentRoomView.swift
//  AnimalHospital
//
//  Matching ref_clinic_landscape.jpg pixel-perfectly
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
            // Soft pleasant clinic room background (matching reference)
            Color(hex: "#E1F5FE")
                .ignoresSafeArea()
            
            VStack(spacing: 8) {
                // Top Header Bar (Matching ref_clinic_landscape.jpg)
                HStack(spacing: 12) {
                    // Back Button in soft white circle
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 38, height: 38)
                                .shadow(color: Color.black.opacity(0.08), radius: 3, y: 1)
                            
                            Image(systemName: "arrow.uturn.backward")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Color(hex: "#FF7043"))
                        }
                    }
                    
                    // Patient Clinic Title
                    Text("Khám Bệnh: \(patient.type.displayName) 🩺")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#263238"))
                    
                    Spacer()
                    
                    // Health Progress Capsule (matching reference)
                    HStack(spacing: 8) {
                        Text("❤️ Sức Khỏe")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#E53935"))
                        
                        let total = Double(engine.patient.wounds.count)
                        let resolved = Double(engine.patient.wounds.filter { $0.isResolved }.count)
                        let ratio = total > 0 ? (resolved / total) : 0.0
                        
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(hex: "#ECEFF1"))
                                .frame(width: 120, height: 10)
                            
                            Capsule()
                                .fill(Color(hex: "#4CAF50"))
                                .frame(width: max(10, 120 * ratio), height: 10)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: ratio)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white))
                    .shadow(color: Color.black.opacity(0.05), radius: 3)
                    
                    // Star Counter Pill
                    HStack(spacing: 4) {
                        Text("⭐")
                            .font(.system(size: 15))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#F57C00"))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white))
                    .shadow(color: Color.black.opacity(0.05), radius: 3)
                    
                    AudioToggleButton()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                // Main Clinic Stage: Large Bed Card + Right Tool Tray
                HStack(spacing: 12) {
                    // Center Stage: Clinic Bed Platform (Matching ref_clinic_landscape.jpg)
                    ZStack(alignment: .topLeading) {
                        // Large White Hospital Bed Card
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.07), radius: 8, x: 0, y: 3)
                        
                        // Grid Icon in top-left corner of the bed card
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(Color(hex: "#CFD8DC"))
                            .padding(14)
                        
                        // Centered Animal with Wounds
                        ZStack {
                            AnimalCharacterView(
                                animalType: engine.patient.type,
                                isSad: !engine.allWoundsResolved,
                                isCelebrating: engine.allWoundsResolved,
                                wounds: engine.patient.wounds,
                                onTapWound: { idx in
                                    engine.handleWoundTapped(index: idx)
                                }
                            )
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
                            
                            // Sparkles reward effect
                            if engine.showSparkles {
                                Text("✨")
                                    .font(.system(size: 46))
                                    .position(x: 160, y: 120)
                                    .transition(.scale)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // Right Medical Tool Tray (Matching ref_clinic_landscape.jpg)
                    ZStack(alignment: .top) {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white.opacity(0.92))
                            .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3)
                        
                        VStack(spacing: 6) {
                            Text("Túi Bác Sĩ 🩺")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundColor(Color(hex: "#455A64"))
                                .padding(.top, 10)
                            
                            // 5 Medical Tools nicely spaced without clipping
                            VStack(spacing: 8) {
                                ForEach(ToolType.allCases) { tool in
                                    ClinicToolSlot(
                                        tool: tool,
                                        isSelected: engine.activeTool == tool,
                                        isRecommended: engine.guideHintTool == tool,
                                        isBeingDragged: engine.draggingTool == tool,
                                        onDragChanged: { location in
                                            engine.handleToolDrag(
                                                tool: tool,
                                                location: location,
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
                            .padding(.top, 4)
                            .padding(.bottom, 8)
                        }
                    }
                    .frame(width: 95)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
            
            // Pop-up Germ Minigame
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
            
            // Next Button on 100% cure (Floating celebratory button)
            if engine.allWoundsResolved {
                VStack {
                    Spacer()
                    Button(action: {
                        viewModel.completeTreatment(for: engine.patient)
                    }) {
                        HStack(spacing: 8) {
                            Text("Bé Đã Khỏi Bệnh! Sang Chuồng Chăm Sóc 🏡")
                            Text("➔")
                        }
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 26)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(hex: "#4CAF50")))
                        .shadow(color: Color(hex: "#4CAF50").opacity(0.4), radius: 8, y: 4)
                    }
                    .padding(.bottom, 20)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            
            // Top-Level Floating Drag Overlay (Tracks finger with 100% visibility, never clipped!)
            if let tool = engine.draggingTool {
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.45))
                        .frame(width: 90, height: 90)
                        .scaleEffect(1.2)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white, Color(hex: "#E0F7FA")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 76, height: 76)
                        .shadow(color: Color.black.opacity(0.35), radius: 10, y: 6)
                    
                    Text(tool.iconEmoji)
                        .font(.system(size: 44))
                }
                .position(x: engine.currentDragLocation.x, y: engine.currentDragLocation.y)
                .allowsHitTesting(false)
                .zIndex(999)
            }
        }
    }
}

// MARK: - Clinic Tool Slot (Matching ref_clinic_landscape.jpg)
struct ClinicToolSlot: View {
    let tool: ToolType
    let isSelected: Bool
    let isRecommended: Bool
    let isBeingDragged: Bool
    let onDragChanged: (CGPoint) -> Void
    let onDragEnded: () -> Void
    let onTap: () -> Void
    
    @State private var pulse: Bool = false
    
    var body: some View {
        ZStack {
            // Pulse circle if recommended
            if isRecommended {
                Circle()
                    .stroke(Color.yellow, lineWidth: 3.5)
                    .frame(width: 54, height: 54)
                    .scaleEffect(pulse ? 1.15 : 0.95)
                    .opacity(pulse ? 0.9 : 0.4)
            }
            
            // Active selection ring
            if isSelected {
                Circle()
                    .stroke(Color(hex: "#4CAF50"), lineWidth: 3)
                    .frame(width: 52, height: 52)
            }
            
            // Soft tool circular bubble
            Circle()
                .fill(
                    isSelected
                    ? LinearGradient(colors: [Color(hex: "#E8F5E9"), Color(hex: "#C8E6C9")], startPoint: .top, endPoint: .bottom)
                    : LinearGradient(colors: [Color.white, Color(hex: "#F5F5F5")], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 46, height: 46)
                .shadow(color: Color.black.opacity(0.08), radius: 2, y: 1)
                .opacity(isBeingDragged ? 0.35 : 1.0)
            
            // Tool Icon
            Text(tool.iconEmoji)
                .font(.system(size: 26))
                .opacity(isBeingDragged ? 0.35 : 1.0)
        }
        .frame(width: 56, height: 50)
        // Drag gesture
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
        .onAppear {
            if isRecommended {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
        }
    }
}
