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
            // Clinic Room Interior Background
            LinearGradient(
                colors: [
                    Color(red: 0.92, green: 0.97, blue: 1.0),
                    Color(red: 0.86, green: 0.93, blue: 0.98)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 12) {
                // Top Header (Back Button, Health Progress, Stars)
                HStack {
                    Button(action: {
                        viewModel.backToHome()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.backward.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Spacer()
                    
                    // Health Progress Meter
                    HStack(spacing: 8) {
                        Text("❤️ Sức Khỏe:")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.pink)
                        
                        // Mini progress dots
                        HStack(spacing: 4) {
                            ForEach(engine.patient.wounds) { wound in
                                Circle()
                                    .fill(wound.isResolved ? Color.green : Color.red.opacity(0.4))
                                    .frame(width: 14, height: 14)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white))
                    .shadow(color: Color.black.opacity(0.06), radius: 4)
                    
                    Spacer()
                    
                    AudioToggleButton()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Prompt Instruction for Toddlers
                if let toolHint = engine.guideHintTool {
                    HStack(spacing: 6) {
                        Text("💡")
                            .font(.system(size: 18))
                        Text(toolHint.hintText)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(.indigo)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.yellow.opacity(0.25)))
                    .transition(.opacity)
                }
                
                Spacer()
                
                // Examination Table & Animal Character
                ZStack {
                    // Clinic Bed Platform
                    RoundedRectangle(cornerRadius: 30)
                        .fill(Color.white)
                        .frame(width: 330, height: 280)
                        .shadow(color: Color.black.opacity(0.07), radius: 12, y: 6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 30)
                                .stroke(Color.blue.opacity(0.12), lineWidth: 3)
                        )
                    
                    // Animal Patient
                    AnimalCharacterView(
                        animalType: engine.patient.type,
                        isSad: !engine.allWoundsResolved,
                        wounds: engine.patient.wounds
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
                    if engine.showSparkles, let location = engine.sparklingEffectLocation {
                        Text("✨")
                            .font(.system(size: 44))
                            .position(x: 160, y: 120)
                            .transition(.scale)
                    }
                }
                .frame(width: 330, height: 280)
                
                Spacer()
                
                // Bottom Medical Tools Tray
                VStack(spacing: 8) {
                    Text("Túi Đồ Bác Sĩ Thú Y 🩺")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(ToolType.allCases) { tool in
                                DraggableToolItem(
                                    tool: tool,
                                    isSelected: engine.activeTool == tool,
                                    isRecommended: engine.guideHintTool == tool,
                                    onDragChanged: { translation, location in
                                        engine.handleToolDrag(
                                            tool: tool,
                                            translation: translation,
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
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                    }
                }
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white.opacity(0.95))
                        .shadow(color: Color.black.opacity(0.08), radius: 8, y: -2)
                )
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
        }
        .onAppear {
            engine.onTreatmentFinished = { treatedPatient in
                viewModel.completeTreatment(for: treatedPatient)
            }
        }
    }
}

