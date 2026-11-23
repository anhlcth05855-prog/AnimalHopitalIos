//
//  ConfettiCelebrationView.swift
//  AnimalHospital
//

import SwiftUI

struct ConfettiCelebrationView: View {
    let message: String
    @State private var animateStars: Bool = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
            
            VStack(spacing: 18) {
                // Celebration stars banner
                HStack(spacing: 12) {
                    ForEach(0..<3) { i in
                        Text("⭐")
                            .font(.system(size: 46))
                            .scaleEffect(animateStars ? 1.2 : 0.8)
                            .rotationEffect(.degrees(animateStars ? Double(i * 15 - 15) : 0))
                    }
                }
                
                Text("🎉 HOÀN THÀNH XUẤT SẮC! 🎉")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundColor(.yellow)
                    .shadow(color: .black.opacity(0.4), radius: 4, x: 0, y: 2)
                
                Text(message)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color.purple.opacity(0.95), Color.indigo.opacity(0.95)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 16)
            )
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.5).repeatForever(autoreverses: true)) {
                animateStars = true
            }
        }
    }
}

