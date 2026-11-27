//
//  ProceduralAnimalShapeView.swift
//  AnimalHospital
//
//  Exact Chibi Procedural Graphics matching the video gameplay
//

import SwiftUI

enum AnimalExpression {
    case sad
    case happy
}

struct ProceduralAnimalShapeView: View {
    let animalType: AnimalType
    var expression: AnimalExpression = .sad
    var isChewing: Bool = false
    var isJumping: Bool = false
    
    @State private var breathing: Bool = false
    @State private var tearDropOffset: CGFloat = 0
    @State private var chewScaleY: CGFloat = 1.0
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cx = w * 0.5
            let cy = h * 0.52
            let radius = min(w, h) * 0.36
            
            ZStack {
                // 1. Lower Chubby Body
                AnimalBodyShape(cx: cx, cy: cy, radius: radius, color: animalType.primaryColor)
                
                // 2. Ears & Species Mane / Headgear
                AnimalEarsAndFeatures(
                    animalType: animalType,
                    cx: cx,
                    cy: cy,
                    radius: radius
                )
                
                // 3. Head Base
                Circle()
                    .fill(animalType == .panda ? Color.white : animalType.primaryColor)
                    .frame(width: radius * 2, height: radius * 2)
                    .overlay(
                        Circle()
                            .stroke(Color(hex: "#212121"), lineWidth: 6)
                    )
                    .position(x: cx, y: cy)
                
                // 4. Species Head Details (Stripes, Snout, Patches)
                SpeciesDetailsView(
                    animalType: animalType,
                    cx: cx,
                    cy: cy,
                    radius: radius
                )
                
                // 5. Expression (Eyes, Mouth, Tears / Joy Smile, Blush)
                ExpressionView(
                    expression: expression,
                    cx: cx,
                    cy: cy,
                    radius: radius,
                    tearDropOffset: tearDropOffset
                )
            }
            .scaleEffect(x: 1.0, y: isChewing ? chewScaleY : (breathing ? 1.03 : 0.97))
            .offset(y: isJumping ? -35 : 0)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                breathing = true
                tearDropOffset = 10
            }
        }
        .onChange(of: isChewing) { newValue in
            if newValue {
                withAnimation(.easeInOut(duration: 0.2).repeatCount(6, autoreverses: true)) {
                    chewScaleY = 0.88
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    chewScaleY = 1.0
                }
            }
        }
    }
}

// MARK: - Lower Body
struct AnimalBodyShape: View {
    let cx: CGFloat
    let cy: CGFloat
    let radius: CGFloat
    let color: Color
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius * 0.45)
                .fill(color)
                .frame(width: radius * 1.7, height: radius * 1.0)
                .overlay(
                    RoundedRectangle(cornerRadius: radius * 0.45)
                        .stroke(Color(hex: "#212121"), lineWidth: 6)
                )
                .position(x: cx, y: cy + radius * 0.9)
            
            // White belly
            RoundedRectangle(cornerRadius: radius * 0.35)
                .fill(Color.white.opacity(0.75))
                .frame(width: radius * 0.9, height: radius * 0.6)
                .position(x: cx, y: cy + radius * 0.95)
        }
    }
}

// MARK: - Ears & Features
struct AnimalEarsAndFeatures: View {
    let animalType: AnimalType
    let cx: CGFloat
    let cy: CGFloat
    let radius: CGFloat
    
    var body: some View {
        ZStack {
            switch animalType {
            case .lion:
                // Fluffy Lion Mane around head
                ForEach(0..<12, id: \.self) { i in
                    let angle = Double(i * 30) * .pi / 180.0
                    let mx = cx + CGFloat(cos(angle)) * (radius * 0.95)
                    let my = cy + CGFloat(sin(angle)) * (radius * 0.95)
                    Circle()
                        .fill(Color.orange)
                        .frame(width: radius * 0.7, height: radius * 0.7)
                        .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 5))
                        .position(x: mx, y: my)
                }
                
            case .sheep:
                // Fluffy Sheep Wool puffs
                ForEach(0..<10, id: \.self) { i in
                    let angle = Double(i * 36) * .pi / 180.0
                    let mx = cx + CGFloat(cos(angle)) * (radius * 0.92)
                    let my = cy + CGFloat(sin(angle)) * (radius * 0.92)
                    Circle()
                        .fill(Color.white)
                        .frame(width: radius * 0.65, height: radius * 0.65)
                        .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 5))
                        .position(x: mx, y: my)
                }
                
            case .elephant:
                // Large floppy elephant ears
                Circle()
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 1.05, height: radius * 1.05)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx - radius * 1.15, y: cy - radius * 0.1)
                
                Circle()
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 1.05, height: radius * 1.05)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx + radius * 1.15, y: cy - radius * 0.1)
                
            case .rabbit:
                // Tall upright bunny ears
                HStack(spacing: radius * 0.4) {
                    BunnyEar(width: radius * 0.5, height: radius * 1.3)
                    BunnyEar(width: radius * 0.5, height: radius * 1.3)
                }
                .position(x: cx, y: cy - radius * 1.2)
                
            case .monkey:
                // Round side ears
                Circle()
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 0.7, height: radius * 0.7)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .overlay(Circle().fill(Color(hex: "#FFCCBC")).frame(width: radius * 0.4, height: radius * 0.4))
                    .position(x: cx - radius * 0.95, y: cy)
                
                Circle()
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 0.7, height: radius * 0.7)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .overlay(Circle().fill(Color(hex: "#FFCCBC")).frame(width: radius * 0.4, height: radius * 0.4))
                    .position(x: cx + radius * 0.95, y: cy)
                
            case .puppy:
                // Drooping puppy ears
                RoundedRectangle(cornerRadius: radius * 0.3)
                    .fill(Color(hex: "#5D4037"))
                    .frame(width: radius * 0.6, height: radius * 1.05)
                    .overlay(RoundedRectangle(cornerRadius: radius * 0.3).stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx - radius * 0.95, y: cy - radius * 0.2)
                
                RoundedRectangle(cornerRadius: radius * 0.3)
                    .fill(Color(hex: "#5D4037"))
                    .frame(width: radius * 0.6, height: radius * 1.05)
                    .overlay(RoundedRectangle(cornerRadius: radius * 0.3).stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx + radius * 0.95, y: cy - radius * 0.2)
                
            case .kitten:
                // Pointed cat ears
                Triangle()
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 0.6, height: radius * 0.7)
                    .overlay(Triangle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx - radius * 0.6, y: cy - radius * 0.9)
                
                Triangle()
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 0.6, height: radius * 0.7)
                    .overlay(Triangle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx + radius * 0.6, y: cy - radius * 0.9)
                
            default:
                // Standard round ears (Tiger, Hippo, Panda)
                Circle()
                    .fill(animalType == .panda ? Color.black : animalType.primaryColor)
                    .frame(width: radius * 0.65, height: radius * 0.65)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .overlay(Circle().fill(Color(hex: "#FFAB91")).frame(width: radius * 0.35, height: radius * 0.35))
                    .position(x: cx - radius * 0.68, y: cy - radius * 0.82)
                
                Circle()
                    .fill(animalType == .panda ? Color.black : animalType.primaryColor)
                    .frame(width: radius * 0.65, height: radius * 0.65)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 6))
                    .overlay(Circle().fill(Color(hex: "#FFAB91")).frame(width: radius * 0.35, height: radius * 0.35))
                    .position(x: cx + radius * 0.68, y: cy - radius * 0.82)
            }
        }
    }
}

struct BunnyEar: View {
    let width: CGFloat
    let height: CGFloat
    
    var body: some View {
        ZStack {
            Capsule()
                .fill(Color.white)
                .frame(width: width, height: height)
                .overlay(Capsule().stroke(Color(hex: "#212121"), lineWidth: 6))
            
            Capsule()
                .fill(Color(hex: "#FF80AB"))
                .frame(width: width * 0.5, height: height * 0.75)
        }
    }
}

// MARK: - Species Details
struct SpeciesDetailsView: View {
    let animalType: AnimalType
    let cx: CGFloat
    let cy: CGFloat
    let radius: CGFloat
    
    var body: some View {
        ZStack {
            switch animalType {
            case .tiger:
                // Tiger stripes
                Rectangle()
                    .fill(Color(hex: "#E65100"))
                    .frame(width: radius * 0.16, height: radius * 0.3)
                    .position(x: cx, y: cy - radius * 0.7)
                
                Rectangle()
                    .fill(Color(hex: "#E65100"))
                    .frame(width: radius * 0.3, height: radius * 0.12)
                    .position(x: cx - radius * 0.7, y: cy - radius * 0.05)
                
                Rectangle()
                    .fill(Color(hex: "#E65100"))
                    .frame(width: radius * 0.3, height: radius * 0.12)
                    .position(x: cx + radius * 0.7, y: cy - radius * 0.05)
                
                // Muzzle
                Circle()
                    .fill(Color(hex: "#FFF3E0"))
                    .frame(width: radius * 0.75, height: radius * 0.75)
                    .overlay(Circle().stroke(Color(hex: "#212121"), lineWidth: 5))
                    .position(x: cx, y: cy + radius * 0.32)
                
            case .panda:
                // Black eye patches
                Circle()
                    .fill(Color.black)
                    .frame(width: radius * 0.48, height: radius * 0.48)
                    .position(x: cx - radius * 0.38, y: cy - radius * 0.08)
                
                Circle()
                    .fill(Color.black)
                    .frame(width: radius * 0.48, height: radius * 0.48)
                    .position(x: cx + radius * 0.38, y: cy - radius * 0.08)
                
            case .hippo:
                // Snout
                RoundedRectangle(cornerRadius: radius * 0.3)
                    .fill(Color(hex: "#9575CD"))
                    .frame(width: radius * 1.3, height: radius * 0.6)
                    .overlay(RoundedRectangle(cornerRadius: radius * 0.3).stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx, y: cy + radius * 0.35)
                
                Circle()
                    .fill(Color(hex: "#311B92"))
                    .frame(width: radius * 0.16, height: radius * 0.16)
                    .position(x: cx - radius * 0.25, y: cy + radius * 0.35)
                
                Circle()
                    .fill(Color(hex: "#311B92"))
                    .frame(width: radius * 0.16, height: radius * 0.16)
                    .position(x: cx + radius * 0.25, y: cy + radius * 0.35)
                
            case .elephant:
                // Trunk
                RoundedRectangle(cornerRadius: radius * 0.18)
                    .fill(animalType.primaryColor)
                    .frame(width: radius * 0.36, height: radius * 0.85)
                    .overlay(RoundedRectangle(cornerRadius: radius * 0.18).stroke(Color(hex: "#212121"), lineWidth: 6))
                    .position(x: cx, y: cy + radius * 0.35)
                
            default:
                Circle()
                    .fill(Color.white.opacity(0.7))
                    .frame(width: radius * 0.7, height: radius * 0.7)
                    .position(x: cx, y: cy + radius * 0.3)
            }
            
            // Nose
            Triangle()
                .fill(Color(hex: "#D81B60"))
                .rotationEffect(.degrees(180))
                .frame(width: radius * 0.24, height: radius * 0.2)
                .position(x: cx, y: cy + radius * 0.18)
        }
    }
}

// MARK: - Expression View
struct ExpressionView: View {
    let expression: AnimalExpression
    let cx: CGFloat
    let cy: CGFloat
    let radius: CGFloat
    let tearDropOffset: CGFloat
    
    var body: some View {
        let eyeY = cy - radius * 0.12
        let eyeSpacing = radius * 0.42
        let eyeSize = radius * 0.24
        
        ZStack {
            // Rosy cheeks
            Circle()
                .fill(Color(hex: "#FF8A80").opacity(0.65))
                .frame(width: radius * 0.36, height: radius * 0.36)
                .position(x: cx - radius * 0.6, y: cy + radius * 0.22)
            
            Circle()
                .fill(Color(hex: "#FF8A80").opacity(0.65))
                .frame(width: radius * 0.36, height: radius * 0.36)
                .position(x: cx + radius * 0.6, y: cy + radius * 0.22)
            
            if expression == .happy {
                // Joyful crescent eyes
                SmilingEye()
                    .stroke(Color(hex: "#212121"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: eyeSize, height: eyeSize * 0.6)
                    .position(x: cx - eyeSpacing, y: eyeY)
                
                SmilingEye()
                    .stroke(Color(hex: "#212121"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: eyeSize, height: eyeSize * 0.6)
                    .position(x: cx + eyeSpacing, y: eyeY)
                
                // Big open smile
                HappyMouth()
                    .fill(Color(hex: "#E91E63"))
                    .frame(width: radius * 0.52, height: radius * 0.35)
                    .overlay(
                        HappyMouth()
                            .stroke(Color(hex: "#212121"), lineWidth: 6)
                    )
                    .position(x: cx, y: cy + radius * 0.46)
                
            } else {
                // SAD / INJURED
                // Drooping sad eyes
                SadEye()
                    .stroke(Color(hex: "#212121"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: eyeSize, height: eyeSize * 0.6)
                    .position(x: cx - eyeSpacing, y: eyeY)
                
                SadEye()
                    .stroke(Color(hex: "#212121"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: eyeSize, height: eyeSize * 0.6)
                    .position(x: cx + eyeSpacing, y: eyeY)
                
                // Falling blue tear droplets
                Circle()
                    .fill(Color(hex: "#42A5F5"))
                    .frame(width: radius * 0.18, height: radius * 0.18)
                    .position(x: cx - eyeSpacing - eyeSize * 0.5, y: eyeY + radius * 0.35 + tearDropOffset)
                
                // Down-turned trembling mouth
                DownturnedMouth()
                    .stroke(Color(hex: "#212121"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: radius * 0.4, height: radius * 0.16)
                    .position(x: cx, y: cy + radius * 0.48)
                
                // Sickness cheek bandage
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(hex: "#FFE082"))
                    .frame(width: radius * 0.35, height: radius * 0.2)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color(hex: "#212121"), lineWidth: 4))
                    .position(x: cx + radius * 0.55, y: cy + radius * 0.12)
            }
        }
    }
}

// MARK: - Shapes
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct SmilingEye: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.minY))
        return p
    }
}

struct SadEye: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.maxY))
        return p
    }
}

struct HappyMouth: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.midX, y: rect.minY), radius: rect.width * 0.5, startAngle: .degrees(0), endAngle: .degrees(180), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct DownturnedMouth: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.minY))
        return p
    }
}

// Color Hex Extension
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex.replacingOccurrences(of: "#", with: ""))
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
