//
//  TreatmentRoomView.swift
//  AnimalHospital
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
            // Clinic Room Background
            LinearGradient(
                colors: [
                    Color(hex: "#E1F5FE"),
                    Color(hex: "#B3E5FC").opacity(0.6)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 6) {
                // Top Header (Back Button, Title, Health Progress, Audio)
                HStack(spacing: 12) {
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        Image(systemName: "arrow.backward.circle.fill")
                            .font(.system(size: 38))
                            .foregroundColor(Color(hex: "#546E7A"))
                    }
                    
                    Text("Khám Bệnh: \(patient.type.displayName) 🩺")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(Color(hex: "#263238"))
                    
                    Spacer()
                    
                    // Health Progress Meter
                    HStack(spacing: 8) {
                        Text("❤️ Sức Khỏe:")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#FF5252"))
                        
                        // Continuous Progress Bar
                        let total = Double(engine.patient.wounds.count)
                        let resolved = Double(engine.patient.wounds.filter { $0.isResolved }.count)
                        let ratio = total > 0 ? (resolved / total) : 0.0
                        
                        GeometryReader { barGeo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color(hex: "#CFD8DC"))
                                    .frame(height: 14)
                                
                                Capsule()
                                    .fill(Color(hex: "#4CAF50"))
                                    .frame(width: max(14, barGeo.size.width * ratio), height: 14)
                                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: ratio)
                            }
                        }
                        .frame(width: 140, height: 14)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.95)))
                    .shadow(color: Color.black.opacity(0.06), radius: 4)
                    
                    Spacer()
                    
                    AudioToggleButton()
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                
                // Prompt Instruction for Toddlers
                if let toolHint = engine.guideHintTool {
                    HStack(spacing: 6) {
                        Text("💡")
                            .font(.system(size: 16))
                        Text(toolHint.hintText)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(Color(hex: "#1A237E"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.yellow.opacity(0.35)))
                    .transition(.opacity)
                }
                
                HStack(spacing: 16) {
                    // Center Stage: Clinic Bed Platform & Animal
                    ZStack {
                        // Clinic Bed Card
                        RoundedRectangle(cornerRadius: 32)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.08), radius: 12, y: 6)
                        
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
                        if engine.showSparkles, let _ = engine.sparklingEffectLocation {
                            Text("✨")
                                .font(.system(size: 52))
                                .position(x: 170, y: 130)
                                .transition(.scale)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.leading, 20)
                    .padding(.bottom, 12)
                    
                    // Right Medical Tool Shelf (Matching video)
                    VStack(spacing: 6) {
                        Text("Túi Bác Sĩ 🩺")
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "#37474F"))
                            .padding(.top, 6)
                        
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 10) {
                                ForEach(ToolType.allCases) { tool in
                                    DraggableToolItem(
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
                            .padding(.vertical, 4)
                        }
                    }
                    .frame(width: 110)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color(hex: "#F0FFFFFF"))
                            .shadow(color: Color.black.opacity(0.08), radius: 6)
                    )
                    .padding(.trailing, 20)
                    .padding(.bottom, 12)
                }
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
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(Color(hex: "#4CAF50")))
                        .shadow(color: Color(hex: "#4CAF50").opacity(0.4), radius: 10, y: 5)
                    }
                    .padding(.bottom, 24)
                    .transition(.scale.combined(with: .opacity))
                }
            }
            
            // Floating Tool Drag Overlay (Rendered at top ZStack layer, NEVER gets clipped or disappears!)
            if let tool = engine.draggingTool {
                ZStack {
                    Circle()
                        .fill(Color.yellow.opacity(0.5))
                        .frame(width: 96, height: 96)
                        .scaleEffect(1.2)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white, Color(hex: "#E0F7FA")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 82, height: 82)
                        .shadow(color: Color.black.opacity(0.35), radius: 12, x: 0, y: 8)
                    
                    Text(tool.iconEmoji)
                        .font(.system(size: 46))
                }
                .position(x: engine.currentDragLocation.x, y: engine.currentDragLocation.y)
                .allowsHitTesting(false)
                .zIndex(999)
            }
        }
    }
}
