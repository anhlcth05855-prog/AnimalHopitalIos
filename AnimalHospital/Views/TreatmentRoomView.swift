//
//  TreatmentRoomView.swift
//  AnimalHospital
//
//  Redesigned to match the reference app (Landscape with Right Medical Shelf)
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
            Color(hex: "#E0F7FA")
                .ignoresSafeArea()
            
            VStack(spacing: 6) {
                // MARK: - Top Navigation Bar (Matching Image 3)
                HStack(spacing: 12) {
                    // Back Button in soft circular container
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 38, height: 38)
                                .shadow(color: Color.black.opacity(0.08), radius: 3, y: 1)
                            
                            Image(systemName: "arrow.uturn.backward")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color(hex: "#FF7043"))
                        }
                    }
                    
                    // Patient Clinic Title
                    Text("Khám Bệnh: \(patient.type.displayName) 🩺")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#263238"))
                    
                    Spacer()
                    
                    // Health Progress Capsule (Fixed height, strictly contained)
                    HStack(spacing: 8) {
                        Text("❤️ Sức Khỏe")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#E53935"))
                        
                        let total = Double(engine.patient.wounds.count)
                        let resolved = Double(engine.patient.wounds.filter { $0.isResolved }.count)
                        let ratio = total > 0 ? (resolved / total) : 0.0
                        
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(hex: "#CFD8DC"))
                                .frame(width: 110, height: 10)
                            
                            Capsule()
                                .fill(Color(hex: "#4CAF50"))
                                .frame(width: max(10, 110 * ratio), height: 10)
                                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: ratio)
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 32)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
                    )
                    
                    // Star Counter Pill
                    HStack(spacing: 4) {
                        Text("⭐")
                            .font(.system(size: 14))
                        Text("\(viewModel.starsCount)")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#F57C00"))
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 3, y: 1)
                    )
                    
                    // Sound Toggle Button
                    AudioToggleButton()
                }
                .frame(height: 42)
                .padding(.horizontal, 20)
                .padding(.top, 4)
                
                // MARK: - Toddler Guide Hint Banner (Compact)
                if let toolHint = engine.guideHintTool {
                    HStack(spacing: 6) {
                        Text("💡")
                            .font(.system(size: 13))
                        Text(toolHint.hintText)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#1A237E"))
                    }
                    .padding(.horizontal, 14)
                    .frame(height: 26)
                    .background(
                        Capsule()
                            .fill(Color.yellow.opacity(0.35))
                    )
                    .transition(.opacity)
                }
                
                // MARK: - Main Clinic Stage: Side-by-Side (Left Bed + Right Tool Shelf)
                HStack(spacing: 12) {
                    // LEFT: Clinic Bed Platform (Matching Image 3)
                    ZStack(alignment: .topLeading) {
                        // Large White Hospital Bed Card
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 3)
                        
                        // Grid Icon in top-left corner of the bed card (Matching Image 3)
                        Button(action: {
                            viewModel.backToHome()
                        }) {
                            Image(systemName: "square.grid.2x2")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(hex: "#90A4AE"))
                                .padding(14)
                        }
                        
                        // Center Animal Patient with Interactive Wounds
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                AnimalCharacterView(
                                    animalType: engine.patient.type,
                                    isSad: !engine.allWoundsResolved,
                                    isCelebrating: engine.allWoundsResolved,
                                    wounds: engine.patient.wounds,
                                    onTapWound: { idx in
                                        engine.handleWoundTapped(index: idx)
                                    }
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
                                Spacer()
                            }
                            Spacer()
                        }
                        
                        // Sparkles effect upon curing
                        if engine.showSparkles {
                            Text("✨")
                                .font(.system(size: 44))
                                .position(x: 170, y: 70)
                                .transition(.scale)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    
                    // RIGHT: Medical Tool Shelf "Túi Bác Sĩ 🩺" (Matching Image 3)
                    VStack(spacing: 4) {
                        Text("Túi Bác Sĩ 🩺")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(hex: "#455A64"))
                            .padding(.top, 6)
                        
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 8) {
                                ForEach(ToolType.allCases) { tool in
                                    VerticalToolSlot(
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
                            .padding(.vertical, 4)
                        }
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
                    .padding(.bottom, 18)
                    .transition(.scale.combined(with: .opacity))
                }
                .zIndex(100)
            }
            
            // Floating Tool Drag Overlay (Rendered at root ZStack layer, 100% visible, never clipped!)
            if let tool = engine.draggingTool {
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.45))
                        .frame(width: 80, height: 80)
                        .scaleEffect(1.2)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white, Color(hex: "#E0F7FA")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 68, height: 68)
                        .shadow(color: Color.black.opacity(0.35), radius: 10, y: 6)
                    
                    Text(tool.iconEmoji)
                        .font(.system(size: 38))
                }
                .position(x: engine.currentDragLocation.x, y: engine.currentDragLocation.y)
                .allowsHitTesting(false)
                .zIndex(999)
            }
        }
    }
}
