//
//  ContentView.swift
//  AnimalHospital
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = HospitalViewModel()
    
    var body: some View {
        ZStack {
            switch viewModel.currentScreen {
            case .homeSelection:
                MainMenuView(viewModel: viewModel)
                    .transition(.asymmetric(insertion: .opacity, removal: .scale))
                
            case .clinicRoom(let patient):
                TreatmentRoomView(viewModel: viewModel, patient: patient)
                    .transition(.slide)
                
            case .paddockCare(let patient):
                PaddockCareView(viewModel: viewModel, patient: patient)
                    .transition(.slide)
                
            case .natureRelease(let patient):
                NatureReleaseView(viewModel: viewModel, patient: patient)
                    .transition(.scale)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: viewModel.currentScreenKey)
    }
}

// Helper to provide animation key for screen enum
extension HospitalViewModel {
    var currentScreenKey: String {
        switch currentScreen {
        case .homeSelection: return "home"
        case .clinicRoom(let p): return "clinic_\(p.id)"
        case .paddockCare(let p): return "paddock_\(p.id)"
        case .natureRelease(let p): return "nature_\(p.id)"
        }
    }
}

