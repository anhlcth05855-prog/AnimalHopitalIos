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
        case .tiger: return "Bé Hổ (Tiger)"
        case .monkey: return "Bé Khỉ (Monkey)"
        case .hippo: return "Bé Hà Mã (Hippo)"
        case .sheep: return "Bé Cừu (Sheep)"
        case .lion: return "Bé Sư Tử (Lion)"
        case .elephant: return "Bé Voi (Elephant)"
        case .panda: return "Gấu Trúc (Panda)"
        case .rabbit: return "Bé Thỏ (Rabbit)"
        case .puppy: return "Chó Cún (Puppy)"
        case .kitten: return "Mèo Con (Kitten)"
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
        case .tiger: return "Thịt tươi"
        case .monkey: return "Chuối tiêu"
        case .hippo: return "Dưa hấu mọng"
        case .sheep: return "Cỏ non xanh"
        case .lion: return "Đùi thịt nướng"
        case .elephant: return "Cây mía ngọt"
        case .panda: return "Tre trúc xanh"
        case .rabbit: return "Củ cà rốt"
        case .puppy: return "Cục xương ngon"
        case .kitten: return "Cá tươi ngon"
        }
    }
    
    var habitatName: String {
        switch self {
        case .tiger: return "Rừng Trúc Xanh"
        case .monkey: return "Vườn Chuối Nhiệt Đới"
        case .hippo: return "Đầm Nước Mát Lành"
        case .sheep: return "Đồng Cỏ Thung Lũng"
        case .lion: return "Đồng Cỏ Xavan"
        case .elephant: return "Khu Rừng Chuối Rậm"
        case .panda: return "Rừng Tre Cao Nguyên"
        case .rabbit: return "Cánh Đồng Hoa Cỏ"
        case .puppy: return "Nông Trại Vui Vẻ"
        case .kitten: return "Khu Vườn Nắng Ấm"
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
