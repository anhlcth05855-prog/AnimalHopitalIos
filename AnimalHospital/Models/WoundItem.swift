//
//  WoundItem.swift
//  AnimalHospital
//

import SwiftUI

enum WoundKind: String {
    case tangledVine     // Needs Scissors
    case thornSplinter    // Needs Tweezers
    case germColony       // Needs Germ Magnifier / Tap to pop
    case rawScratch       // Needs Ointment + Bandage
}

struct WoundItem: Identifiable {
    let id = UUID()
    let kind: WoundKind
    var position: CGPoint  // Normalized position (0...1, 0...1) relative to animal body
    var isResolved: Bool = false
    var requiredTool: ToolType
    
    // Multi-step progress (e.g., ointment applied -> now need bandage)
    var progress: Double = 0.0
    var germsRemaining: Int = 3
    
    var iconEmoji: String {
        switch kind {
        case .tangledVine: return "🌿"
        case .thornSplinter: return "🌵"
        case .germColony: return "👾"
        case .rawScratch: return isResolved ? "✨" : "🩹"
        }
    }
}

// MARK: - Paddock Cleaning Tasks
enum PaddockMessKind: String {
    case trashDebris      // Cần nhặt vào sọt rác (Broom / Hand)
    case mudPuddle        // Cần dùng vòi nước rửa (Water Hose)
    case dirtyFence       // Cần dùng bọt biển lau sạch (Sponge)
    case hungryBowl       // Cần kéo thức ăn vào đĩa (Feeding)
}

struct PaddockMessItem: Identifiable {
    let id = UUID()
    let kind: PaddockMessKind
    var position: CGPoint
    var isCleaned: Bool = false
    var cleanProgress: Double = 0.0 // 0.0 to 1.0 for scrubbing
}

