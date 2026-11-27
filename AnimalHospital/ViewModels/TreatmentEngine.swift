//
//  TreatmentEngine.swift
//  AnimalHospital
//

import SwiftUI
import Combine

class TreatmentEngine: ObservableObject {
    @Published var patient: AnimalPatient
    @Published var activeTool: ToolType? = nil
    @Published var draggingTool: ToolType? = nil
    @Published var isDragging: Bool = false
    @Published var currentDragLocation: CGPoint = .zero
    
    // Germ minigame popup state
    @Published var showGermPopup: Bool = false
    @Published var activeGermWoundIndex: Int? = nil
    @Published var popupGermsCount: Int = 3
    
    // Visual indicators
    @Published var sparklingEffectLocation: CGPoint? = nil
    @Published var showSparkles: Bool = false
    @Published var guideHintTool: ToolType? = nil
    
    var onTreatmentFinished: ((AnimalPatient) -> Void)?
    
    init(patient: AnimalPatient) {
        self.patient = patient
        updateGuideHint()
    }
    
    var allWoundsResolved: Bool {
        patient.wounds.allSatisfy { $0.isResolved }
    }
    
    var remainingWoundsCount: Int {
        patient.wounds.filter { !$0.isResolved }.count
    }
    
    func selectTool(_ tool: ToolType) {
        activeTool = tool
        AudioManager.shared.playSound(.tap)
        HapticFeedbackManager.shared.selection()
    }
    
    // MARK: - Drag & Drop Fine Motor Skills Logic
    func handleToolDrag(tool: ToolType, location: CGPoint, animalFrame: CGRect) {
        draggingTool = tool
        isDragging = true
        currentDragLocation = location
        activeTool = tool
        
        // Define effective animal bounds (fallback if zero)
        let effectiveAnimalRect: CGRect
        if animalFrame.width > 60 && animalFrame.height > 60 {
            effectiveAnimalRect = animalFrame.insetBy(dx: -20, dy: -20)
        } else {
            effectiveAnimalRect = CGRect(x: 40, y: 40, width: 420, height: 350)
        }
        
        // Check collision between tool location and wounds on the animal
        for index in patient.wounds.indices {
            let wound = patient.wounds[index]
            guard !wound.isResolved else { continue }
            
            // Calculate absolute wound position in current frame
            let woundAbsolutePos = CGPoint(
                x: effectiveAnimalRect.origin.x + (wound.position.x * effectiveAnimalRect.width),
                y: effectiveAnimalRect.origin.y + (wound.position.y * effectiveAnimalRect.height)
            )
            
            // Toddler-friendly hit testing:
            // 1. Within 100 points of the wound center
            // 2. OR anywhere inside the animal frame if the dragged tool matches this wound
            let distance = hypot(location.x - woundAbsolutePos.x, location.y - woundAbsolutePos.y)
            let matches = isMatchingTool(tool: tool, wound: wound)
            
            if (distance < 100 || (effectiveAnimalRect.contains(location) && matches)) && matches {
                processToolHit(tool: tool, woundIndex: index, hitLocation: woundAbsolutePos)
                break
            }
        }
    }
    
    func handleToolDragEnded() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
            draggingTool = nil
            isDragging = false
        }
    }
    
    // MARK: - Direct Tap to Heal (Super accessible for 2-3 year old toddlers)
    func handleWoundTapped(index: Int) {
        guard index < patient.wounds.count else { return }
        let wound = patient.wounds[index]
        guard !wound.isResolved else { return }
        
        // Use active tool if matches, otherwise auto-select the right tool
        let toolToUse = (activeTool != nil && isMatchingTool(tool: activeTool!, wound: wound))
            ? activeTool!
            : wound.requiredTool
        
        activeTool = toolToUse
        let dummyPos = CGPoint(x: 200, y: 200)
        processToolHit(tool: toolToUse, woundIndex: index, hitLocation: dummyPos)
    }
    
    private func isMatchingTool(tool: ToolType, wound: WoundItem) -> Bool {
        switch wound.kind {
        case .tangledVine:
            return tool == .scissors
        case .thornSplinter:
            return tool == .tweezers
        case .germColony:
            return tool == .germMagnifier || tool == .disinfectantSpray
        case .rawScratch:
            return (wound.progress < 0.5 && tool == .ointment) || (wound.progress >= 0.5 && tool == .bandage) || tool == .ointment || tool == .bandage
        }
    }
    
    // MARK: - Process Treatment Hit
    private func processToolHit(tool: ToolType, woundIndex: Int, hitLocation: CGPoint) {
        let wound = patient.wounds[woundIndex]
        
        // Case 1: Tangled Vine + Scissors
        if wound.kind == .tangledVine && tool == .scissors {
            resolveWound(index: woundIndex, location: hitLocation, sound: .cutScissors)
        }
        // Case 2: Thorn Splinter + Tweezers
        else if wound.kind == .thornSplinter && tool == .tweezers {
            resolveWound(index: woundIndex, location: hitLocation, sound: .pluckTweezer)
        }
        // Case 3: Germ Colony + Germ Magnifier / Spray
        else if wound.kind == .germColony && (tool == .germMagnifier || tool == .disinfectantSpray) {
            // Trigger germ minigame popup
            activeGermWoundIndex = woundIndex
            popupGermsCount = 4
            showGermPopup = true
            AudioManager.shared.playSound(.sprayDisinfectant)
            HapticFeedbackManager.shared.mediumImpact()
        }
        // Case 4: Raw Scratch -> First Ointment, then Bandage
        else if wound.kind == .rawScratch {
            if wound.progress < 0.5 && (tool == .ointment || tool == .bandage) {
                patient.wounds[woundIndex].progress = 0.5
                patient.wounds[woundIndex].requiredTool = .bandage
                triggerSparkles(at: hitLocation)
                AudioManager.shared.playSound(.creamRub)
                HapticFeedbackManager.shared.mediumImpact()
                updateGuideHint()
            } else if wound.progress >= 0.5 && (tool == .bandage || tool == .ointment) {
                resolveWound(index: woundIndex, location: hitLocation, sound: .bandageStick)
            }
        }
    }
    
    func popGermInMiniGame(at index: Int) {
        AudioManager.shared.playSound(.germPop)
        HapticFeedbackManager.shared.lightImpact()
        popupGermsCount -= 1
        
        if popupGermsCount <= 0 {
            // All germs in this colony cleared!
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.showGermPopup = false
                if let woundIdx = self.activeGermWoundIndex {
                    self.resolveWound(
                        index: woundIdx,
                        location: CGPoint(x: 200, y: 300),
                        sound: .starReward
                    )
                }
            }
        }
    }
    
    private func resolveWound(index: Int, location: CGPoint, sound: SoundEffect) {
        patient.wounds[index].isResolved = true
        patient.wounds[index].progress = 1.0
        triggerSparkles(at: location)
        AudioManager.shared.playSound(sound)
        HapticFeedbackManager.shared.success()
        
        updateGuideHint()
        
        if allWoundsResolved {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.onTreatmentFinished?(self.patient)
            }
        }
    }
    
    private func triggerSparkles(at location: CGPoint) {
        sparklingEffectLocation = location
        showSparkles = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            self.showSparkles = false
        }
    }
    
    func updateGuideHint() {
        if let nextWound = patient.wounds.first(where: { !$0.isResolved }) {
            guideHintTool = nextWound.requiredTool
        } else {
            guideHintTool = nil
        }
    }
}
