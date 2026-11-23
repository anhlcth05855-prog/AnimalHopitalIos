//
//  HospitalViewModel.swift
//  AnimalHospital
//
//  Native Swift & SwiftUI for iOS 15+
//

import SwiftUI
import Combine

enum AppScreen {
    case homeSelection
    case clinicRoom(AnimalPatient)
    case paddockCare(AnimalPatient)
    case natureRelease(AnimalPatient)
}

class HospitalViewModel: ObservableObject {
    @Published var currentScreen: AppScreen = .homeSelection
    @Published var patients: [AnimalPatient] = []
    @Published var starsCount: Int = 0
    
    init() {
        setupDefaultPatients()
    }
    
    func setupDefaultPatients() {
        // Full 10 native animal patients
        patients = AnimalType.allCases.map { createPatient(for: $0) }
    }
    
    private func createPatient(for type: AnimalType) -> AnimalPatient {
        // Create initial ailments based on animal characteristics
        let wounds = [
            WoundItem(kind: .tangledVine, position: CGPoint(x: 0.28, y: 0.45), isResolved: false, requiredTool: .scissors),
            WoundItem(kind: .thornSplinter, position: CGPoint(x: 0.72, y: 0.40), isResolved: false, requiredTool: .tweezers),
            WoundItem(kind: .germColony, position: CGPoint(x: 0.35, y: 0.65), isResolved: false, requiredTool: .germMagnifier),
            WoundItem(kind: .rawScratch, position: CGPoint(x: 0.65, y: 0.62), isResolved: false, requiredTool: .ointment)
        ]
        
        let messes = [
            PaddockMessItem(kind: .trashDebris, position: CGPoint(x: 0.25, y: 0.75), isCleaned: false),
            PaddockMessItem(kind: .mudPuddle, position: CGPoint(x: 0.50, y: 0.80), isCleaned: false),
            PaddockMessItem(kind: .dirtyFence, position: CGPoint(x: 0.78, y: 0.68), isCleaned: false),
            PaddockMessItem(kind: .hungryBowl, position: CGPoint(x: 0.50, y: 0.55), isCleaned: false)
        ]
        
        return AnimalPatient(type: type, wounds: wounds, paddockMess: messes)
    }
    
    func selectAnimal(_ patient: AnimalPatient) {
        AudioManager.shared.playSound(.tap)
        HapticFeedbackManager.shared.selection()
        currentScreen = .clinicRoom(patient)
    }
    
    func completeTreatment(for patient: AnimalPatient) {
        if let idx = patients.firstIndex(where: { $0.id == patient.id }) {
            patients[idx].isTreated = true
            starsCount += 1
            AudioManager.shared.playSound(.cheerCelebration)
            HapticFeedbackManager.shared.success()
            currentScreen = .paddockCare(patients[idx])
        }
    }
    
    func completePaddockCare(for patient: AnimalPatient) {
        if let idx = patients.firstIndex(where: { $0.id == patient.id }) {
            patients[idx].isPaddockCleaned = true
            patients[idx].isFed = true
            starsCount += 2
            AudioManager.shared.playSound(.happyAnimal)
            HapticFeedbackManager.shared.success()
            currentScreen = .natureRelease(patients[idx])
        }
    }
    
    func releaseAnimalBackToNature(for patient: AnimalPatient) {
        if let idx = patients.firstIndex(where: { $0.id == patient.id }) {
            patients[idx].isReleased = true
            starsCount += 3
            AudioManager.shared.playSound(.cheerCelebration)
            HapticFeedbackManager.shared.success()
            
            // Return to home
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                self.currentScreen = .homeSelection
            }
        }
    }
    
    func backToHome() {
        AudioManager.shared.playSound(.tap)
        HapticFeedbackManager.shared.lightImpact()
        currentScreen = .homeSelection
    }
}
