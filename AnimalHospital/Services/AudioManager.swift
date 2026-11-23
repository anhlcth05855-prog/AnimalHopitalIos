//
//  AudioManager.swift
//  AnimalHospital
//

import Foundation
import AVFoundation

enum SoundEffect: String {
    case tap = "tap"
    case cutScissors = "cut"
    case pluckTweezer = "pluck"
    case sprayDisinfectant = "spray"
    case creamRub = "rub"
    case bandageStick = "stick"
    case germPop = "pop"
    case waterSplash = "water"
    case broomSweep = "sweep"
    case munchEat = "munch"
    case happyAnimal = "happy"
    case cheerCelebration = "cheer"
    case starReward = "star"
}

class AudioManager: ObservableObject {
    static let shared = AudioManager()
    
    @Published var isMuted: Bool = false
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    
    private init() {
        configureAudioSession()
    }
    
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to configure audio session: \(error.localizedDescription)")
        }
    }
    
    func playSound(_ effect: SoundEffect) {
        guard !isMuted else { return }
        
        // In case audio files are bundled, play them
        if let path = Bundle.main.path(forResource: effect.rawValue, ofType: "mp3") {
            let url = URL(fileURLWithPath: path)
            do {
                let player = try AVAudioPlayer(contentsOf: url)
                player.play()
                audioPlayers[effect.rawValue] = player
            } catch {
                print("Could not play sound \(effect.rawValue): \(error)")
            }
        } else {
            // System audio fallback feedback if sound files are not yet in bundle
            playSystemSoundFallback(effect)
        }
    }
    
    private func playSystemSoundFallback(_ effect: SoundEffect) {
        let systemSoundID: SystemSoundID
        switch effect {
        case .tap:
            systemSoundID = 1104
        case .cutScissors, .pluckTweezer:
            systemSoundID = 1057
        case .germPop:
            systemSoundID = 1103
        case .sprayDisinfectant, .waterSplash:
            systemSoundID = 1054
        case .creamRub, .bandageStick:
            systemSoundID = 1105
        case .munchEat:
            systemSoundID = 1016
        case .cheerCelebration, .happyAnimal:
            systemSoundID = 1025
        case .starReward, .broomSweep:
            systemSoundID = 1026
        }
        AudioServicesPlaySystemSound(systemSoundID)
    }
    
    func toggleMute() {
        isMuted.toggle()
    }
}

