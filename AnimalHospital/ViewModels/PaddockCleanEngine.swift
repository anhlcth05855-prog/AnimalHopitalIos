//
//  PaddockCleanEngine.swift
//  AnimalHospital
//

import SwiftUI
import Combine

struct PaddockDirtItem: Identifiable {
    let id: Int
    let emoji: String
    let name: String
    let xOffset: CGFloat
    let yOffset: CGFloat
    var isCleaned: Bool = false
}

class PaddockCleanEngine: ObservableObject {
    @Published var patient: AnimalPatient
    
    // Dirt items on the paddock ground
    @Published var dirtItems: [PaddockDirtItem] = [
        PaddockDirtItem(id: 0, emoji: "🍂", name: "Dry leaves", xOffset: -140, yOffset: 75),
        PaddockDirtItem(id: 1, emoji: "💩", name: "Pet poop", xOffset: -50, yOffset: 90),
        PaddockDirtItem(id: 2, emoji: "🟤", name: "Mud puddle", xOffset: 60, yOffset: 85),
        PaddockDirtItem(id: 3, emoji: "🧃", name: "Trash box", xOffset: 150, yOffset: 75)
    ]
    
    // Sponge dragging
    @Published var isDraggingSponge: Bool = false
    @Published var spongeLocation: CGPoint = .zero
    
    // Food dragging
    @Published var draggingFoodEmoji: String? = nil
    @Published var draggingFoodName: String = ""
    @Published var foodDragLocation: CGPoint = .zero
    
    // Status counts
    @Published var foodEatenCount: Int = 0            // 3 bites to full
    @Published var isAnimalHappyEating: Bool = false
    @Published var showCleanCelebration: Bool = false
    @Published var flyingFoodEmoji: String? = nil
    
    var onPaddockCareCompleted: ((AnimalPatient) -> Void)?
    
    init(patient: AnimalPatient) {
        self.patient = patient
    }
    
    var trashPickedCount: Int {
        dirtItems.filter { $0.isCleaned }.count
    }
    
    var isPaddockFullyCleaned: Bool {
        trashPickedCount >= dirtItems.count
    }
    
    var isFullySatisfied: Bool {
        isPaddockFullyCleaned && foodEatenCount >= 3
    }
    
    // MARK: - Cleaning Actions
    
    func cleanDirtItem(byId id: Int) {
        guard let idx = dirtItems.firstIndex(where: { $0.id == id && !$0.isCleaned }) else { return }
        dirtItems[idx].isCleaned = true
        AudioManager.shared.playSound(.broomSweep)
        HapticFeedbackManager.shared.lightImpact()
        checkCompletion()
    }
    
    func cleanNextDirtItem() {
        if let next = dirtItems.first(where: { !$0.isCleaned }) {
            cleanDirtItem(byId: next.id)
        }
    }
    
    func checkSpongeCollision(at location: CGPoint, dirtFrames: [Int: CGRect]) {
        for item in dirtItems where !item.isCleaned {
            if let frame = dirtFrames[item.id] {
                let dist = hypot(location.x - frame.midX, location.y - frame.midY)
                if dist < 65 {
                    cleanDirtItem(byId: item.id)
                    AudioManager.shared.playSound(.waterSplash)
                    break
                }
            }
        }
    }
    
    // MARK: - Feeding Actions
    
    func feedBite(foodEmoji: String, isFavorite: Bool) {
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
    
    func feedFood(correctFood: Bool) {
        feedBite(foodEmoji: patient.type.favoriteFoodEmoji, isFavorite: correctFood)
    }
    
    // Sweep trash compatibility
    func sweepTrashItem(index: Int) {
        if index < dirtItems.count {
            dirtItems[index].isCleaned = true
            AudioManager.shared.playSound(.broomSweep)
            HapticFeedbackManager.shared.lightImpact()
            checkCompletion()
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
