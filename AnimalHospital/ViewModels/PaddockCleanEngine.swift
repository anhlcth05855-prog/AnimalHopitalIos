//
//  PaddockCleanEngine.swift
//  AnimalHospital
//

import SwiftUI
import Combine

enum CleanTool: String, CaseIterable, Identifiable {
    case waterHose = "hose"
    case spongeScrubber = "sponge"
    case broom = "broom"
    case foodBowl = "food"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .waterHose: return "Vòi Xịt Nước"
        case .spongeScrubber: return "Bọt Biển Lau"
        case .broom: return "Chổi Quét Rác"
        case .foodBowl: return "Thức Ăn Ngon"
        }
    }
    
    var iconEmoji: String {
        switch self {
        case .waterHose: return "🚿"
        case .spongeScrubber: return "🧽"
        case .broom: return "🧹"
        case .foodBowl: return "🥣"
        }
    }
}

class PaddockCleanEngine: ObservableObject {
    @Published var patient: AnimalPatient
    @Published var selectedTool: CleanTool = .waterHose
    @Published var draggedOffset: CGSize = .zero
    @Published var isDraggingTool: Bool = false
    
    // Status
    @Published var mudCleanProgress: Double = 0.0      // 0.0 to 1.0
    @Published var trashPickedCount: Int = 0          // 3 items to pick
    @Published var fenceScrubProgress: Double = 0.0   // 0.0 to 1.0
    @Published var foodEatenCount: Int = 0            // 3 bites to full
    
    @Published var isAnimalHappyEating: Bool = false
    @Published var showCleanCelebration: Bool = false
    
    var onPaddockCareCompleted: ((AnimalPatient) -> Void)?
    
    init(patient: AnimalPatient) {
        self.patient = patient
    }
    
    var isPaddockFullyCleaned: Bool {
        mudCleanProgress >= 1.0 && trashPickedCount >= 3 && fenceScrubProgress >= 1.0
    }
    
    var isFullySatisfied: Bool {
        isPaddockFullyCleaned && foodEatenCount >= 3
    }
    
    func selectTool(_ tool: CleanTool) {
        selectedTool = tool
        AudioManager.shared.playSound(.tap)
        HapticFeedbackManager.shared.selection()
    }
    
    // Handle sweeping trash
    func sweepTrashItem(index: Int) {
        guard selectedTool == .broom else { return }
        trashPickedCount += 1
        AudioManager.shared.playSound(.broomSweep)
        HapticFeedbackManager.shared.lightImpact()
        checkCompletion()
    }
    
    // Handle water spraying mud
    func sprayWaterOnMud() {
        guard selectedTool == .waterHose else { return }
        mudCleanProgress = min(1.0, mudCleanProgress + 0.25)
        AudioManager.shared.playSound(.waterSplash)
        HapticFeedbackManager.shared.lightImpact()
        checkCompletion()
    }
    
    // Handle sponge scrubbing
    func scrubFence() {
        guard selectedTool == .spongeScrubber else { return }
        fenceScrubProgress = min(1.0, fenceScrubProgress + 0.25)
        AudioManager.shared.playSound(.creamRub)
        HapticFeedbackManager.shared.lightImpact()
        checkCompletion()
    }
    
    // Handle feeding animal (drag food to mouth)
    func feedBite() {
        guard foodEatenCount < 3 else { return }
        foodEatenCount += 1
        isAnimalHappyEating = true
        AudioManager.shared.playSound(.munchEat)
        HapticFeedbackManager.shared.mediumImpact()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isAnimalHappyEating = false
            self.checkCompletion()
        }
    }
    
    private func checkCompletion() {
        if isFullySatisfied && !showCleanCelebration {
            showCleanCelebration = true
            patient.isPaddockCleaned = true
            patient.isFed = true
            AudioManager.shared.playSound(.cheerCelebration)
            HapticFeedbackManager.shared.success()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                self.onPaddockCareCompleted?(self.patient)
            }
        }
    }
}

