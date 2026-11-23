//
//  AudioToggleButton.swift
//  AnimalHospital
//

import SwiftUI

struct AudioToggleButton: View {
    @ObservedObject var audio = AudioManager.shared
    
    var body: some View {
        Button(action: {
            audio.toggleMute()
            HapticFeedbackManager.shared.lightImpact()
        }) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 46, height: 46)
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                
                Text(audio.isMuted ? "🔇" : "🔊")
                    .font(.system(size: 24))
            }
        }
    }
}

