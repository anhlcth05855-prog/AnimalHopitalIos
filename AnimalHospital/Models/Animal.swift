//
//  Animal.swift
//  AnimalHospital
//
//  Native Swift & SwiftUI for iOS 15+
//

import SwiftUI

enum AnimalType: String, CaseIterable, Identifiable {
    case tiger = "tiger"
    case monkey = "monkey"
    case hippo = "hippo"
    case sheep = "sheep"
    case lion = "lion"
    case elephant = "elephant"
    case panda = "panda"
    case rabbit = "rabbit"
    case puppy = "puppy"
    case kitten = "kitten"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .tiger: return "Little Tiger"
        case .monkey: return "Little Monkey"
        case .hippo: return "Little Hippo"
        case .sheep: return "Little Sheep"
        case .lion: return "Little Lion"
        case .elephant: return "Little Elephant"
        case .panda: return "Panda Bear"
        case .rabbit: return "Little Rabbit"
        case .puppy: return "Cute Puppy"
        case .kitten: return "Cute Kitten"
        }
    }
    
    var iconEmoji: String {
        switch self {
        case .tiger: return "🐯"
        case .monkey: return "🐵"
        case .hippo: return "🦛"
        case .sheep: return "🐑"
        case .lion: return "🦁"
        case .elephant: return "🐘"
        case .panda: return "🐼"
        case .rabbit: return "🐰"
        case .puppy: return "🐶"
        case .kitten: return "🐱"
        }
    }
    
    var primaryColor: Color {
        switch self {
        case .tiger: return Color.orange
        case .monkey: return Color.brown.opacity(0.8)
        case .hippo: return Color.indigo.opacity(0.6)
        case .sheep: return Color.cyan.opacity(0.6)
        case .lion: return Color.yellow.opacity(0.85)
        case .elephant: return Color.blue.opacity(0.5)
        case .panda: return Color.gray.opacity(0.7)
        case .rabbit: return Color.pink.opacity(0.5)
        case .puppy: return Color.brown.opacity(0.6)
        case .kitten: return Color.orange.opacity(0.6)
        }
    }
    
    var favoriteFoodEmoji: String {
        switch self {
        case .tiger: return "🥩"
        case .monkey: return "🍌"
        case .hippo: return "🍉"
        case .sheep: return "🌿"
        case .lion: return "🍖"
        case .elephant: return "🎋"
        case .panda: return "🎍"
        case .rabbit: return "🥕"
        case .puppy: return "🦴"
        case .kitten: return "🐟"
        }
    }
    
    var favoriteFoodName: String {
        switch self {
        case .tiger: return "Fresh Meat"
        case .monkey: return "Sweet Banana"
        case .hippo: return "Juicy Watermelon"
        case .sheep: return "Green Grass"
        case .lion: return "Grilled Steak"
        case .elephant: return "Sweet Cane"
        case .panda: return "Green Bamboo"
        case .rabbit: return "Crispy Carrot"
        case .puppy: return "Tasty Bone"
        case .kitten: return "Fresh Fish"
        }
    }
    
    var habitatName: String {
        switch self {
        case .tiger: return "Green Bamboo Forest"
        case .monkey: return "Tropical Garden"
        case .hippo: return "Cool Clear River"
        case .sheep: return "Sunny Green Valley"
        case .lion: return "Savanna Grassland"
        case .elephant: return "Lush Rainforest"
        case .panda: return "Highland Bamboo Forest"
        case .rabbit: return "Sunny Flower Meadow"
        case .puppy: return "Happy Pet Farm"
        case .kitten: return "Warm Sunny Garden"
        }
    }
}

struct AnimalPatient: Identifiable {
    let id = UUID()
    let type: AnimalType
    var isTreated: Bool = false
    var isPaddockCleaned: Bool = false
    var isFed: Bool = false
    var isReleased: Bool = false
    
    // Initial ailments
    var wounds: [WoundItem]
    var paddockMess: [PaddockMessItem]
}
