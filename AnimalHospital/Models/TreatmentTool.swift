//
//  TreatmentTool.swift
//  AnimalHospital
//

import SwiftUI

enum ToolType: String, CaseIterable, Identifiable {
    case scissors = "scissors"
    case tweezers = "tweezers"
    case disinfectantSpray = "spray"
    case ointment = "ointment"
    case bandage = "bandage"
    case germMagnifier = "germ_magnifier"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .scissors: return "Safety Scissors"
        case .tweezers: return "Gentle Tweezers"
        case .disinfectantSpray: return "Healing Spray"
        case .ointment: return "Soothing Cream"
        case .bandage: return "Cute Bandage"
        case .germMagnifier: return "Germ Cleaner"
        }
    }
    
    var iconEmoji: String {
        switch self {
        case .scissors: return "✂️"
        case .tweezers: return "🥢"
        case .disinfectantSpray: return "🧴"
        case .ointment: return "🩹"
        case .bandage: return "❤️🩹"
        case .germMagnifier: return "🔍"
        }
    }
    
    var hintText: String {
        switch self {
        case .scissors: return "Drag scissors to the vines to cut them free!"
        case .tweezers: return "Use tweezers to pluck out thorns!"
        case .disinfectantSpray: return "Spray to wash away germs and clean!"
        case .ointment: return "Apply soothing cream on the sore spot!"
        case .bandage: return "Apply a cute bandage to protect the spot!"
        case .germMagnifier: return "Tap the germs to clean them all!"
        }
    }
}
