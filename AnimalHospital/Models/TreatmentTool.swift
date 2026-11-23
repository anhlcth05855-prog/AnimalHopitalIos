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
        case .scissors: return "Kéo Cắt Dây"
        case .tweezers: return "Nhíp Gắp Gai"
        case .disinfectantSpray: return "Xịt Khử Trùng"
        case .ointment: return "Kem Thuốc Mỡ"
        case .bandage: return "Băng Cá Nhân"
        case .germMagnifier: return "Kính Diệt Khuẩn"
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
        case .scissors: return "Kéo kéo tới dây leo để cắt giải thoát bé!"
        case .tweezers: return "Dùng nhíp chạm vào gai để gắp ra!"
        case .disinfectantSpray: return "Xịt dung dịch làm sạch vi khuẩn!"
        case .ointment: return "Bôi thuốc mỡ xoa dịu vết sưng!"
        case .bandage: return "Dán băng gạc xinh xắn để bảo vệ!"
        case .germMagnifier: return "Chạm vào vi khuẩn để tiêu diệt chúng!"
        }
    }
}

